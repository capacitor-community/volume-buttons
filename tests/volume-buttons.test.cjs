const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { test } = require('node:test');
const vm = require('node:vm');

test('forwards volume presses and errors but hides the terminal watch response', async () => {
  const calls = [];
  let activeCallback;
  const nativePlugin = {
    isWatching: async () => ({ value: true }),
    watchVolume: async (options, callback) => {
      calls.push({ options, callback });
      if (activeCallback) {
        callback({ watchError: 'Volume buttons has already been watched' });
      } else {
        activeCallback = callback;
      }
      return String(calls.length);
    },
    clearWatch: async () => {
      activeCallback(undefined);
      activeCallback = undefined;
    },
  };
  class CapacitorException extends Error {}
  const exports = {};
  const code = fs.readFileSync(path.join(__dirname, '../dist/plugin.cjs.js'), 'utf8');
  vm.runInNewContext(code, {
    exports,
    require: (id) => {
      assert.equal(id, '@capacitor/core');
      return { registerPlugin: () => nativePlugin, CapacitorException, WebPlugin: class {} };
    },
  });

  const events = [];
  const errors = [];
  const onPress = (event, error) => {
    if (error) {
      errors.push(error);
    } else {
      events.push(event?.direction);
    }
  };

  const plugin = exports.VolumeButtons;
  assert.equal(await plugin.watchVolume({ disableSystemVolumeHandler: true }, onPress), '1');
  assert.equal(calls[0].options.disableSystemVolumeHandler, true);
  assert.equal((await plugin.isWatching()).value, true);
  calls[0].callback({ direction: 'up' });
  assert.equal(await plugin.watchVolume({}, onPress), '2');
  calls[0].callback({ direction: 'down' });
  await plugin.clearWatch();
  calls[0].callback({});
  assert.equal(await plugin.watchVolume({}, onPress), '3');
  calls[2].callback({ direction: 'up' });
  const nativeError = new CapacitorException('Native error');
  calls[2].callback(null, nativeError);

  assert.deepEqual(events, ['up', 'down', 'up']);
  assert.equal(errors.length, 2);
  assert.equal(errors[0].message, 'Volume buttons has already been watched');
  assert.equal(errors[1], nativeError);
});
