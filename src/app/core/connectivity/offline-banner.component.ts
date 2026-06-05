import { ChangeDetectionStrategy, Component, inject } from '@angular/core';
import { ConnectivityService } from './connectivity.service';

/**
 * Banner global que aparece cuando el navegador pierde conexión (E3).
 * Se monta en AppComponent → visible en cualquier pantalla del portal.
 */
@Component({
  selector: 'app-offline-banner',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    @if (!connectivity.online()) {
      <div class="offline-banner" role="status" aria-live="polite">
        <i class="pi pi-wifi" aria-hidden="true"></i>
        Sin conexión — tus cambios se enviarán al reconectar
      </div>
    }
  `,
  styles: [`
    .offline-banner {
      position: fixed;
      left: 0;
      right: 0;
      bottom: 0;
      z-index: 9999;
      display: flex;
      align-items: center;
      justify-content: center;
      gap: .5rem;
      padding: .6rem 1rem;
      font-size: .875rem;
      font-weight: 600;
      color: #fff;
      background: #b91c1c;
      box-shadow: 0 -2px 12px rgba(0, 0, 0, .25);
    }
  `],
})
export class OfflineBannerComponent {
  protected readonly connectivity = inject(ConnectivityService);
}
