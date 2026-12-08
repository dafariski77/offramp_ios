browser.runtime.onMessage.addListener((message) => {
  if (message && message.type === "sessionEnd") {
    return browser.runtime.sendNativeMessage("com.straysheepdev.offramp", message);
  }
});
