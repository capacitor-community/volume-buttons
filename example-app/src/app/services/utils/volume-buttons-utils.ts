import { Injectable, OnDestroy } from '@angular/core';
import { Platform } from '@ionic/angular';
import { Subject } from 'rxjs';

// NATIVE
import { VolumeButtons, VolumeButtonsOptions, VolumeButtonsCallback, VolumeButtonsResult } from '@capacitor-community/volume-buttons';

@Injectable({
    providedIn: 'root',
})
export class VolumeButtonsUtils implements OnDestroy {

    public readonly volumeButtonEvents = new Subject<VolumeButtonsResult["direction"]>();

    constructor(
        private platform: Platform
    ) { }

    /**
     * Method to check if the hardware volume buttons are watched and clear the watch if they are
     *
     * @returns {Promise<void>}
     */
    public async checkAndClearVolumeButtonsWatched(): Promise<void> {
        const isVolumeButtonsWatched = await this.isVolumeButtonsWatched();
        if (isVolumeButtonsWatched === true) {
            await this.clearWatch();
        }
    }

    public async isVolumeButtonsWatched(): Promise<boolean | undefined> {

        try {
            const { value: isVolumeButtonsWatched } = await VolumeButtons.isWatching();
            return isVolumeButtonsWatched;
        } catch (error) {
            console.error('[VolumeButtonsUtils] isVolumeButtonsWatched - failed to check if the hardware volume buttons are watched', error);
        }
        return false;

    }

    public async watchVolumeButtons(): Promise<void> {

        const options: VolumeButtonsOptions = {};
        const callback: VolumeButtonsCallback = (result: VolumeButtonsResult, err?: any) => {
            if (err) {
                console.error('[VolumeButtonsUtils] watchVolume - error returned in the callback', err);
                return;
            }
            if (result?.direction === 'up' || result?.direction === 'down') {
                this.volumeButtonEvents.next(result.direction);
            }
        };
        if (this.platform.is('ios')) {
            options.disableSystemVolumeHandler = true;
        } else if (this.platform.is('android')) {
            options.suppressVolumeIndicator = true;
        }
        try {
            await VolumeButtons.watchVolume(options, callback);
        } catch (error) {
            console.error('[VolumeButtonsUtils] watchVolume - failed to start watching the hardware volume buttons', error);
        }
    }

    public async clearWatch(): Promise<void> {

        try {
            await VolumeButtons.clearWatch();
        } catch (error) {
            console.error('[VolumeButtonsUtils] clearWatch - failed to clear watch for the hardware volume buttons', error);
        }
    }

    // eslint-disable-next-line @angular-eslint/no-empty-lifecycle-method
    public async ngOnDestroy(): Promise<void> {
        await this.checkAndClearVolumeButtonsWatched();
    }

}
