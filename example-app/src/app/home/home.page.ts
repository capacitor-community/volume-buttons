import { Component, OnDestroy, signal } from '@angular/core';
import {
  IonHeader, IonButton, IonToolbar, IonTitle, IonContent, IonCard, IonCardContent
} from '@ionic/angular/standalone';

import { Subscription } from 'rxjs';

// PROVIDERS
import { VolumeButtonsUtils } from '../services/utils/volume-buttons-utils';

@Component({
  selector: 'app-home',
  templateUrl: 'home.page.html',
  styleUrls: ['home.page.scss'],
  imports: [
    IonButton, IonHeader, IonToolbar, IonTitle, IonContent, IonCard, IonCardContent
  ]
})
export class HomePage implements OnDestroy {

  public readonly presses = signal({ up: 0, down: 0 });
  public watching = false;

  private readonly volumeButtonEventsSub: Subscription;

  constructor(private volumeButtonsUtils: VolumeButtonsUtils) {
    this.volumeButtonEventsSub = this.volumeButtonsUtils.volumeButtonEvents.subscribe(direction => {
      this.presses.update(counts => ({
        ...counts,
        [direction]: counts[direction] + 1
      }));
    });
  }

  public async watchVolumeButtonsPressed(): Promise<void> {
    await this.volumeButtonsUtils.watchVolumeButtons();
    await this.refreshWatchStatus();
  }

  public async unwatchVolumeButtonsPressed(): Promise<void> {
    await this.volumeButtonsUtils.clearWatch();
    await this.refreshWatchStatus();
  }

  public async refreshWatchStatus(): Promise<void> {
    this.watching = await this.volumeButtonsUtils.isVolumeButtonsWatched() === true;
  }

  public ngOnDestroy(): void {
    this.volumeButtonEventsSub.unsubscribe();
    void this.volumeButtonsUtils.checkAndClearVolumeButtonsWatched();
  }
}
