/**
 * Frontend: src/index.ts
 *
 * Tiny Mymo tester UI for the local AWS Blocks spike.
 *
 * This proves:
 * - auth works
 * - signed-in users can create moments
 * - moments can be listed
 * - moments can be edited/deleted
 */
import { api, authApi } from 'aws-blocks';
import {
  AccountMenuBar,
  AuthenticatedContent,
  onAuthChange,
} from '@aws-blocks/blocks/ui';
import { html, render } from 'lit-html';

const defaultPrompt = 'What made you pause today?';

// Auth menu
const menuBarEl = document.getElementById('menu-bar')!;
menuBarEl.appendChild(AccountMenuBar(authApi));

onAuthChange(authApi, (user) => {
  document.getElementById('signInMessage')!.style.display =
    user == null ? '' : 'none';
});

// App shown when authenticated
document.getElementById('app')!.appendChild(
  AuthenticatedContent(authApi, () => {
    const container = document.createElement('div');

    type Moment = {
      userId: string;
      momentId: string;
      prompt: string;
      caption: string;
      momentType: 'photo' | 'text';
      textMomentText?: string;
      textMomentBackgroundId?: string;
      textMomentFontId?: string;
      textMomentFontSize?: number;
      textMomentAlign?: 'left' | 'center' | 'right';
      textMomentStickers?: string[];
      version: number;
      createdAt: number;
      updatedAt: number;
    };

    let moments: Moment[] = [];
    let loading = false;
    let errorMessage = '';

    async function load() {
      loading = true;
      errorMessage = '';
      redraw();

      try {
        moments = await api.listMoments();
      } catch (error) {
        errorMessage =
          error instanceof Error ? error.message : 'Could not load moments.';
      } finally {
        loading = false;
        redraw();
      }
    }

    function redraw() {
      render(
        html`
          <main style="max-width:760px;margin:0 auto;padding:24px;font-family:system-ui,sans-serif">
            <header style="margin-bottom:24px">
              <h1 style="margin:0 0 6px">Mymo Blocks test</h1>
              <p style="margin:0;color:#666">
                Local AWS Blocks backend test for creating and listing moments.
              </p>
            </header>

            ${errorMessage
              ? html`
                  <div style="margin-bottom:16px;padding:12px;border:1px solid #f2a6a6;background:#fff1f1;border-radius:12px;color:#8a1f1f">
                    ${errorMessage}
                  </div>
                `
              : null}

            <section style="margin-bottom:24px;padding:16px;border:1px solid #ddd;border-radius:16px">
              <h2 style="margin-top:0">Create photo-style moment</h2>

              <label style="display:block;margin-bottom:10px">
                <span style="display:block;font-weight:600;margin-bottom:4px">Today's prompt</span>
                <input
                  id="photo-prompt"
                  type="text"
                  .value=${defaultPrompt}
                  style="width:100%;box-sizing:border-box;padding:10px;border:1px solid #ccc;border-radius:10px"
                />
              </label>

              <label style="display:block;margin-bottom:10px">
                <span style="display:block;font-weight:600;margin-bottom:4px">Caption</span>
                <textarea
                  id="photo-caption"
                  rows="3"
                  placeholder="A small moment from today..."
                  style="width:100%;box-sizing:border-box;padding:10px;border:1px solid #ccc;border-radius:10px"
                ></textarea>
              </label>

              <button @click=${createPhotoMoment}>
                Create photo-style moment
              </button>
            </section>

            <section style="margin-bottom:24px;padding:16px;border:1px solid #ddd;border-radius:16px">
              <h2 style="margin-top:0">Create text moment</h2>

              <label style="display:block;margin-bottom:10px">
                <span style="display:block;font-weight:600;margin-bottom:4px">Today's prompt</span>
                <input
                  id="text-prompt"
                  type="text"
                  .value=${defaultPrompt}
                  style="width:100%;box-sizing:border-box;padding:10px;border:1px solid #ccc;border-radius:10px"
                />
              </label>

              <label style="display:block;margin-bottom:10px">
                <span style="display:block;font-weight:600;margin-bottom:4px">Text moment</span>
                <textarea
                  id="text-moment"
                  rows="4"
                  placeholder="Write the moment itself..."
                  style="width:100%;box-sizing:border-box;padding:10px;border:1px solid #ccc;border-radius:10px"
                ></textarea>
              </label>

              <button @click=${createTextMoment}>
                Create text moment
              </button>
            </section>

            <section>
              <div style="display:flex;align-items:center;justify-content:space-between;gap:12px;margin-bottom:12px">
                <h2 style="margin:0">Your moments</h2>
                <button @click=${load}>Refresh</button>
              </div>

              ${loading
                ? html`<p>Loading moments...</p>`
                : moments.length === 0
                  ? html`<p style="color:#666">No moments yet.</p>`
                  : html`
                      <div style="display:grid;gap:12px">
                        ${moments.map(renderMoment)}
                      </div>
                    `}
            </section>
          </main>
        `,
        container,
      );
    }

    function renderMoment(moment: Moment) {
      const createdAt = new Date(moment.createdAt).toLocaleString();

      return html`
        <article style="padding:16px;border:1px solid #ddd;border-radius:16px;background:#fff">
          <div style="display:flex;justify-content:space-between;gap:12px;margin-bottom:8px">
            <strong>
              ${moment.momentType === 'text' ? 'Text moment' : 'Photo-style moment'}
            </strong>
            <span style="font-size:0.85rem;color:#666">${createdAt}</span>
          </div>

          <p style="margin:0 0 8px">
            <strong>Prompt:</strong> ${moment.prompt}
          </p>

          ${moment.momentType === 'text'
            ? html`
                <div style="padding:14px;border-radius:14px;background:#f6f1e8;margin-bottom:10px">
                  ${moment.textMomentText || html`<em>No text</em>`}
                </div>
              `
            : html`
                <p style="margin:0 0 10px">
                  ${moment.caption || html`<em>No caption</em>`}
                </p>
              `}

          <div style="display:flex;gap:8px;flex-wrap:wrap">
            ${moment.momentType === 'text'
              ? html`
                  <button @click=${() => editTextMoment(moment)}>
                    Edit text
                  </button>
                `
              : html`
                  <button @click=${() => editCaption(moment)}>
                    Edit caption
                  </button>
                `}

            <button @click=${() => remove(moment.momentId)}>
              Delete
            </button>
          </div>
        </article>
      `;
    }

    async function createPhotoMoment() {
      const promptInput = container.querySelector('#photo-prompt') as HTMLInputElement;
      const captionInput = container.querySelector('#photo-caption') as HTMLTextAreaElement;

      const prompt = promptInput.value.trim() || defaultPrompt;
      const caption = captionInput.value.trim();

      await api.createMoment({
        prompt,
        caption,
        momentType: 'photo',
      });

      captionInput.value = '';
      await load();
    }

    async function createTextMoment() {
      const promptInput = container.querySelector('#text-prompt') as HTMLInputElement;
      const textInput = container.querySelector('#text-moment') as HTMLTextAreaElement;

      const prompt = promptInput.value.trim() || defaultPrompt;
      const textMomentText = textInput.value.trim();

      if (!textMomentText) {
        return;
      }

      await api.createMoment({
        prompt,
        caption: '',
        momentType: 'text',
        textMomentText,
        textMomentBackgroundId: 'cozy_cream',
        textMomentFontId: 'quicksand',
        textMomentFontSize: 22,
        textMomentAlign: 'center',
        textMomentStickers: [],
      });

      textInput.value = '';
      await load();
    }

    async function editCaption(moment: Moment) {
      const nextCaption = window.prompt('Edit caption', moment.caption);

      if (nextCaption == null) {
        return;
      }

      await api.updateCaption(
        moment.momentId,
        nextCaption,
        moment.version,
      );

      await load();
    }

    async function editTextMoment(moment: Moment) {
      const nextText = window.prompt(
        'Edit text moment',
        moment.textMomentText ?? '',
      );

      if (nextText == null || !nextText.trim()) {
        return;
      }

      await api.updateTextMoment(
        moment.momentId,
        {
          textMomentText: nextText.trim(),
          textMomentBackgroundId: moment.textMomentBackgroundId ?? 'cozy_cream',
          textMomentFontId: moment.textMomentFontId ?? 'quicksand',
          textMomentFontSize: moment.textMomentFontSize ?? 22,
          textMomentAlign: moment.textMomentAlign ?? 'center',
          textMomentStickers: moment.textMomentStickers ?? [],
        },
        moment.version,
      );

      await load();
    }

    async function remove(momentId: string) {
      await api.deleteMoment(momentId);
      await load();
    }

    (async () => {
      try {
        const channel = await api.subscribeMoments();
        const sub = channel.subscribe(() => load());
        await sub.established;
      } catch {
      }
    })();

    load();
    return container;
  }),
);