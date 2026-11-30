<script lang="ts">
  import WarningCircleIcon from 'phosphor-svelte/lib/WarningCircleIcon';
  import ArrowClockwiseIcon from 'phosphor-svelte/lib/ArrowClockwiseIcon';
  import Button from './Button.svelte';
  import { tInternal } from '../i18n/t.js';

  interface Props {
    title?: string;
    body?: string;
    retry?: () => void;
  }

  let { title = '', body = '', retry }: Props = $props();
</script>

<div class="dt-state" role="alert" aria-live="polite">
  <WarningCircleIcon aria-hidden="true" size="16" weight="regular" color="var(--danger)" />
  <p class="dt-state__title">{title || tInternal('dovetail.error.title')}</p>
  <p class="dt-state__body">{body || tInternal('dovetail.error.body')}</p>
  {#if retry}
    <Button variant="secondary" size="sm" onclick={retry}>
      <ArrowClockwiseIcon aria-hidden="true" size="16" weight="regular" />
      {tInternal('dovetail.error.retry')}
    </Button>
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
