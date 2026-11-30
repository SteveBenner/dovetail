<script lang="ts">
  import { tick, type Snippet } from 'svelte';
  import Failure from './Failure.svelte';
  import { runtime, hostEvent } from '../shell/state.svelte.js';

  interface Props {
    name: string;
    fallback?: Record<string, string>;
    crashed?: Record<string, string>;
    contained?: Record<string, string>;
    children: Snippet;
  }

  let { name, fallback, crashed, contained, children }: Props = $props();

  const entry = $derived(runtime.contained[name]);

  function reason(error: unknown): string {
    return error instanceof Error ? error.message : String(error);
  }

  function report(error: unknown): void {
    const message = reason(error);
    hostEvent('dovetail-boundary-error', { name, message });
    if (runtime.development) console.warn(`D-RUN-009 ${name} crashed: ${message}`);
  }

  function firstElementAfter(parent: Node, before: Node | null, after: Node | null): HTMLElement | null {
    if (before && before.parentNode !== parent) return null;
    let node = before ? before.nextSibling : parent.firstChild;
    while (node && node !== after) {
      if (node instanceof HTMLElement) return node;
      node = node.nextSibling;
    }
    return null;
  }

  function focusRestored(target: HTMLElement): void {
    if (target.matches('.dt-failure')) {
      target.querySelector<HTMLElement>('.dt-failure__action button')?.focus();
      return;
    }
    if (!target.hasAttribute('tabindex')) {
      target.setAttribute('tabindex', '-1');
      target.addEventListener('blur', () => target.removeAttribute('tabindex'), { once: true });
    }
    target.focus({ preventScroll: true });
  }

  function retryKeepingFocus(reset: () => void): (event?: Event) => void {
    return (event) => {
      const card = (event?.currentTarget as Element | null)?.closest('.dt-failure') ?? null;
      const parent = card?.parentNode ?? null;
      const before = card?.previousSibling ?? null;
      const after = card?.nextSibling ?? null;
      const hadFocus = !!card && card.contains(document.activeElement);
      reset();
      if (!hadFocus || !parent) return;
      void tick().then(() => {
        const active = document.activeElement;
        if (active && active !== document.body) return;
        const target = firstElementAfter(parent, before, after);
        if (target) focusRestored(target);
      });
    };
  }
</script>

{#if entry}
  <Failure tone="warning" {name} stage={entry.stage} message={entry.reason} {...fallback} {...contained} />
{:else}
  <svelte:boundary onerror={report}>
    {@render children()}
    {#snippet failed(error, reset)}
      <Failure tone="danger" {name} message={reason(error)} retry={retryKeepingFocus(reset)} {...fallback} {...crashed} />
    {/snippet}
  </svelte:boundary>
{/if}
