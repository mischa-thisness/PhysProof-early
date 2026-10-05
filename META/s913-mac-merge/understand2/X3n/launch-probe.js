const puppeteer = require(process.argv[2] + '/tests/node_modules/puppeteer');
const args = process.argv[3] === 'full' ? ['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage','--disable-gpu','--use-gl=swiftshader'] : ['--no-sandbox','--disable-setuid-sandbox'];
puppeteer.launch({ headless: true, args, dumpio: true }).then(async b => { console.log('LAUNCH OK', await b.version()); await b.close(); }).catch(e => { console.log('LAUNCH FAIL', String(e.message).slice(0, 600)); process.exitCode = 1; });
