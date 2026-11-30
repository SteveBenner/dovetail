<script lang="ts">
  import { onDestroy } from 'svelte';
  import CloudSlashIcon from 'phosphor-svelte/lib/CloudSlashIcon';
  import { tInternal } from '../i18n/t.js';

  interface Props {
    what?: string;
    retry?: () => void;
    retry_after_s?: number;
  }

  let { what = '', retry, retry_after_s }: Props = $props();

  const initialSeconds = $derived(retry_after_s ?? 0);
  let remaining = $state(0);
  let timer: ReturnType<typeof setInterval> | null = null;

  $effect(() => {
    remaining = initialSeconds;
    if (timer) clearInterval(timer);
    if (retry_after_s && retry) {
      timer = setInterval(() => {
        remaining -= 1;
        if (remaining <= 0) {
          if (timer) clearInterval(timer);
          retry?.();
        }
      }, 1000);
    }
  });

  onDestroy(() => {
    if (timer) clearInterval(timer);
  });
</script>

<div class="dt-state" role="status" aria-live="polite">
  <CloudSlashIcon aria-hidden="true" size="16" weight="regular" color="var(--warning)" />
  <p class="dt-state__title">{tInternal('dovetail.unavailable.title', { what: what || tInternal('dovetail.unavailable.what_default') })}</p>
  {#if retry_after_s}
    <p class="dt-state__body">{tInternal('dovetail.unavailable.retrying', { seconds: Math.max(0, remaining) })}</p>
  {:else}
    <p class="dt-state__body">{tInternal('dovetail.unavailable.body')}</p>
  {/if}
</div>

<style>
  .dt-state {
    display: grid;
    grid-template-columns: auto minmax(0, 1fr);
    column-gap: var(--space-2);
    row-gap: var(--space-1);
    align-items: center;
    padding: var(--space-3) 0;
  }
  .dt-state > :global(svg) {
    grid-column: 1;
    grid-row: 1;
  }
  .dt-state__title {
    grid-column: 2;
    grid-row: 1;
    margin: 0;
    font-size: var(--type-sm);
    line-height: var(--type-sm-leading);
    font-weight: var(--weight-semibold);
    color: var(--text);
  }
  .dt-state__body {
    grid-column: 2;
    grid-row: 2;
    margin: 0;
    font-size: var(--type-sm);
    line-height: var(--type-sm-leading);
    color: var(--text-dim);
    max-width: 60ch;
  }
  .dt-state > :global(.dt-button) {
    grid-column: 2;
    grid-row: 3;
    justify-self: start;
    margin-top: var(--space-1);
  }
</style>
