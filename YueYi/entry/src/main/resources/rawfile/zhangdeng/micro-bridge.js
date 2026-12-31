/* ============================================================
 * micro-bridge.js —— 掌灯 × 鸿蒙原生相机桥（Web 端）
 *
 * 在 $rawfile 等非安全上下文里 navigator.mediaDevices.getUserMedia 不可用。
 * 本脚本接管 getUserMedia，返回一个伪 video 对象，
 * 同时把最新的原生帧画进一张离屏 canvas，供手势引擎读取。
 *
 * 原生侧（NativeCameraBridge）持续调用 window.__zdbPushFrame(base64)。
 * ============================================================ */
(function () {
  'use strict';
  if (window.__ZD_BRIDGE__) return;
  window.__ZD_BRIDGE__ = true;

  var W = 640, H = 480;
  var queue = [];
  var frameSeq = 0;
  var activeVideo = null;
  var canvas = null;
  var cctx = null;

  function ensureCanvas() {
    if (canvas) return;
    canvas = document.createElement('canvas');
    canvas.width = W;
    canvas.height = H;
    cctx = canvas.getContext('2d', { willReadFrequently: false });
  }

  function bump() {
    frameSeq++;
    if (activeVideo) {
      activeVideo.currentTime = frameSeq / 1000;
      activeVideo.readyState = 4;
      activeVideo.videoWidth = W;
      activeVideo.videoHeight = H;
    }
  }

  window.__zdbPushFrame = function (b64) {
    queue.push(b64);
    if (queue.length > 3) queue.shift();
    drain();
  };

  function drain() {
    if (queue.length === 0) return;
    var b64 = queue.shift();
    var img = new Image();
    img.onload = function () {
      ensureCanvas();
      W = img.naturalWidth || W;
      H = img.naturalHeight || H;
      if (canvas.width !== W || canvas.height !== H) {
        canvas.width = W;
        canvas.height = H;
      }
      cctx.drawImage(img, 0, 0, W, H);
      bump();
      drain();
    };
    img.onerror = function () { drain(); };
    img.src = 'data:image/jpeg;base64,' + b64;
  }

  /* 伪 video：给 getUserMedia 的调用方一个「看起来像 video」的对象 */
  function makeFakeVideo() {
    ensureCanvas();
    var v = {
      srcObject: {
        getTracks: function () {
          return [{
            readyState: 'live',
            stop: function () {
              try {
                if (window.zdNative && window.zdNative.stopCamera) window.zdNative.stopCamera();
              } catch (e) {}
            }
          }];
        }
      },
      currentTime: 0,
      readyState: 4,
      muted: true,
      playsInline: true,
      width: W,
      height: H,
      videoWidth: W,
      videoHeight: H,
      autoplay: true,
      loop: false,
      paused: false,
      hidden: false,
      /* 关键：手势引擎优先读这个属性做 canvas drawImage 源 */
      __zdbCanvas: function () { ensureCanvas(); return canvas; },
      play: function () { return Promise.resolve(); },
      pause: function () {}
    };
    activeVideo = v;
    return v;
  }

  /* 原生相机桥：等原生真的启起来（或失败）再把伪 video 交给页面 */
  var pending = null;
  window.__zdbCameraReady = function () {
    if (pending) {
      var p = pending;
      pending = null;
      p.resolve(makeFakeVideo());
    }
  };
  window.__zdbCameraFail = function () {
    if (pending) {
      var p = pending;
      pending = null;
      p.reject(new Error('native camera unavailable'));
    }
  };

  function install() {
    var md = navigator.mediaDevices;
    if (!md) {
      md = {};
      try {
        Object.defineProperty(navigator, 'mediaDevices', { value: md, configurable: true });
      } catch (e) {}
    }
    md.getUserMedia = function () {
      return new Promise(function (resolve, reject) {
        pending = { resolve: resolve, reject: reject };
        try {
          if (window.zdNative && window.zdNative.startCamera) {
            window.zdNative.startCamera();
          } else {
            pending = null;
            reject(new Error('native camera bridge missing'));
            return;
          }
        } catch (e) {
          pending = null;
          reject(e);
          return;
        }
        setTimeout(function () {
          if (pending) {
            pending = null;
            reject(new Error('camera start timeout'));
          }
        }, 8000);
      });
    };
    md.enumerateDevices = function () {
      return Promise.resolve([{ kind: 'videoinput', deviceId: 'native-bridge', label: '原生相机桥' }]);
    };
    window.__ZD_BRIDGE_READY__ = true;
  }

  install();
})();
