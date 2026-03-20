// Component styles (mobile responsive overrides, tablet tweaks)
export const COMPONENT_CSS = `
/* === Bottom Tab Bar (phone only) === */
.bottom-tab-bar {
  display: none;
}
@media (max-width: 599px) {
  .bottom-tab-bar {
    display: flex;
    position: fixed;
    bottom: 0;
    left: 0;
    right: 0;
    height: 52px;
    background: color-mix(in srgb, var(--bg1) 90%, transparent);
    backdrop-filter: blur(12px);
    -webkit-backdrop-filter: blur(12px);
    border-top: 1px solid var(--border);
    z-index: 100;
    justify-content: space-around;
    align-items: center;
    padding-bottom: env(safe-area-inset-bottom, 0px);
  }
  .bottom-tab-item {
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    min-width: 44px;
    min-height: 44px;
    font-size: 9px;
    color: var(--text3);
    text-decoration: none;
    gap: 2px;
    padding: 4px 12px;
    border-radius: 6px;
    border: none;
    background: none;
    cursor: pointer;
    font-family: inherit;
  }
  .bottom-tab-item.active {
    color: var(--amber);
  }
  .bottom-tab-icon {
    font-size: 18px;
    line-height: 1;
  }
}

/* === Touch Target Enforcement (phone + tablet) === */
@media (max-width: 1023px) {
  .nav-link {
    min-height: 44px;
    min-width: 44px;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    padding: 12px;
  }
}
`;
