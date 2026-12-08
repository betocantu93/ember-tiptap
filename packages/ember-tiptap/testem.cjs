'use strict';

if (typeof module !== 'undefined') {
  module.exports = {
    test_page: [
      'tests/index.html?hidepassed',
      'tests/android/index.html?hidepassed',
    ],
    cwd: 'dist-tests',
    disable_watching: true,
    // TAP output for scripts/parity.mjs (which upstream tests ran and passed)
    report_file: 'test-results/qunit.tap',
    launch_in_ci: ['Chrome'],
    launch_in_dev: ['Chrome'],
    browser_start_timeout: 120,
    browser_args: {
      Chrome: {
        ci: [
          // --no-sandbox is needed when running Chrome inside a container
          process.env.CI ? '--no-sandbox' : null,
          '--headless=new',
          '--disable-dev-shm-usage',
          '--disable-software-rasterizer',
          '--mute-audio',
          '--remote-debugging-port=0',
          '--window-size=1440,900',
        ].filter(Boolean),
      },
    },
  };
}
