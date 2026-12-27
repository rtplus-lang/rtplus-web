let shellPromise = null;
let shellInstance = null;
let noticeUnsub = null;

async function getShell(initialSession, onNotice) {
  if (!shellPromise) {
    const shellUrl = new URL("../chunks/rt-shell.mjs", import.meta.url).href;
    shellPromise = import(shellUrl).then((mod) => {
      shellInstance = mod.createShell({ session: initialSession || "es|dark" });
      return shellInstance;
    });
  }
  const shell = await shellPromise;
  if (noticeUnsub) {
    noticeUnsub();
    noticeUnsub = null;
  }
  if (typeof onNotice === "function") {
    noticeUnsub = shell.onEvent("notice:show", (msg) => onNotice(String(msg ?? "")));
  }
  return shell;
}

export function mount_examples(session, on_notice, on_ready) {
  if (typeof document === "undefined") {
    on_ready(false);
    return;
  }
  Promise.all([getShell(session, on_notice), import("./clipboard.js")])
    .then(async ([shell, clipboardMod]) => {
      shell.setSession(session || "es|dark");
      const target = document.querySelector("#examples-mount");
      if (!target) {
        on_ready(false);
        return;
      }
      await shell.mount("examples", "#examples-mount", { js: { clipboard: clipboardMod } });
      on_ready(true);
    })
    .catch((err) => {
      if (typeof console !== "undefined" && console.error) {
        console.error("rtplus shell_loader error:", err);
      }
      on_ready(false);
    });
}

export function sync_shell_session(session) {
  if (shellInstance) {
    shellInstance.setSession(session || "es|dark");
  }
}

export function unmount_examples() {
  if (shellInstance) {
    shellInstance.unmount("examples");
  }
  if (noticeUnsub) {
    noticeUnsub();
    noticeUnsub = null;
  }
}
