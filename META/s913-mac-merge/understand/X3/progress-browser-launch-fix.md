File: tests/progress-browser.js (line 33, unique match)
OLD:
    const launch = { headless: true, args: ['--no-sandbox', '--disable-setuid-sandbox'] };
NEW:
    // Standard launch flags (docs/DASHBOARD-GUIDE.md, Puppeteer launch args): required on the Linux builder (s911 merge precedent).
    const launch = { headless: true, args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage', '--disable-gpu', '--use-gl=swiftshader'] };
