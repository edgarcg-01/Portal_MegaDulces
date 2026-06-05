import { Component } from '@angular/core';
import { RouterOutlet } from '@angular/router';
import { OfflineBannerComponent } from './core/connectivity/offline-banner.component';

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [RouterOutlet, OfflineBannerComponent],
  template: `
    <router-outlet></router-outlet>
    <app-offline-banner></app-offline-banner>
  `,
})
export class AppComponent {}
