export type WebTheme = "light" | "dark";
export const themeStorageKey = "wero-theme";
export const themeChangedEvent = "wero-theme-change";

export const themeBootstrap = `(function(){var t=null;try{t=localStorage.getItem('wero-theme')}catch(e){}if(t!=='light'&&t!=='dark'){t=window.matchMedia('(prefers-color-scheme: dark)').matches?'dark':'light'}document.documentElement.dataset.theme=t;document.documentElement.style.colorScheme=t})()`;
