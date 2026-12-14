import { CapacitorException, registerPlugin } from '@capacitor/core';

import type { VolumeButtonsPlugin, VolumeButtonsResult } from './definitions';

type NativeWatchResult = VolumeButtonsResult | { watchError: string } | null | undefined;

interface NativeVolumeButtonsPlugin extends Omit<VolumeButtonsPlugin, 'watchVolume'> {
  watchVolume(
    options: Parameters<VolumeButtonsPlugin['watchVolume']>[0],
    callback: (result: NativeWatchResult, error?: CapacitorException) => void,
  ): ReturnType<VolumeButtonsPlugin['watchVolume']>;
}

const nativePlugin = registerPlugin<NativeVolumeButtonsPlugin>('VolumeButtons', {
  web: () => import('./web').then((m) => new m.VolumeButtonsWeb()),
});

const VolumeButtons: VolumeButtonsPlugin = {
  isWatching: () => nativePlugin.isWatching(),
  watchVolume: (options, callback) =>
    nativePlugin.watchVolume(options, (result, error) => {
      if (error) {
        callback(result as VolumeButtonsResult, error);
      } else if (result && 'watchError' in result) {
        // A final result releases the bridge callback on both platforms.
        callback(null as unknown as VolumeButtonsResult, new CapacitorException(result.watchError));
      } else if (result && (result.direction === 'up' || result.direction === 'down')) {
        callback(result);
      }
    }),
  clearWatch: () => nativePlugin.clearWatch(),
};

export * from './definitions';
export { VolumeButtons };
