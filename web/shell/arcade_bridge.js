(function () {
  const hostQueue = [];
  const gameListeners = new Set();
  const analyticsEvents = [];
  const state = {
    session: null,
    config: {},
    gameReady: false,
  };

  function enqueue(type, payload) {
    hostQueue.push({
      type,
      payload: payload || {},
      receivedAt: Date.now(),
    });
  }

  function notifyGameListeners(message) {
    gameListeners.forEach((handler) => {
      try {
        handler(message);
      } catch (error) {
        console.error("KillatamataArcade listener failed", error);
      }
    });
  }

  function sendToGame(type, payload) {
    enqueue(type, payload);
  }

  function onFromGame(handler) {
    gameListeners.add(handler);
    return function unsubscribe() {
      gameListeners.delete(handler);
    };
  }

  function setSession(session) {
    state.session = session || null;
    enqueue("session.updated", session || {});
  }

  function setConfig(config) {
    state.config = Object.assign({}, state.config, config || {});
    enqueue("config.updated", state.config);
  }

  function requestFullscreen() {
    const target = document.getElementById("game-shell") || document.documentElement;
    if (target.requestFullscreen) {
      return target.requestFullscreen();
    }
    return Promise.resolve();
  }

  function emitAnalytics(eventName, payload) {
    const event = {
      source: "killatamata-arcade",
      eventName,
      payload: payload || {},
      timestamp: Date.now(),
    };
    analyticsEvents.push(event);
    window.dispatchEvent(new CustomEvent("killatamata:analytics", { detail: event }));
    try {
      if (window.parent && window.parent !== window) {
        window.parent.postMessage({ source: "killatamata-arcade", type: "analytics", payload: event }, "*");
      }
    } catch (error) {
      console.warn("Could not post analytics event", error);
    }
    return event;
  }

  function consumeHostQueue() {
    const pending = hostQueue.splice(0, hostQueue.length);
    return JSON.stringify(pending);
  }

  function emitFromGame(message) {
    const normalized = message || {};
    notifyGameListeners(normalized);
    try {
      if (window.parent && window.parent !== window) {
        window.parent.postMessage({ source: "killatamata-game", message: normalized }, "*");
      }
    } catch (error) {
      console.warn("Could not post game message", error);
    }
  }

  function setGameReady() {
    state.gameReady = true;
    const badge = document.getElementById("bridge-status");
    if (badge) {
      badge.textContent = "Bridge ready";
    }
  }

  window.addEventListener("message", (event) => {
    const data = event.data;
    if (!data || data.source !== "killatamata-host") {
      return;
    }
    if (data.type === "session.updated") {
      setSession(data.payload || {});
      return;
    }
    if (data.type === "config.updated") {
      setConfig(data.payload || {});
      return;
    }
    sendToGame(data.type, data.payload || {});
  });

  window.KillatamataArcade = {
    sendToGame,
    onFromGame,
    setSession,
    setConfig,
    requestFullscreen,
    emitAnalytics,
    getState() {
      return JSON.parse(JSON.stringify(state));
    },
    __consumeHostQueue: consumeHostQueue,
    __emitFromGame: emitFromGame,
    __setGameReady: setGameReady,
  };

  const defaultConfig = {
    environment: "local",
    websocketUrl: "",
  };
  setConfig(defaultConfig);
})();
