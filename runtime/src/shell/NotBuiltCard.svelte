<script lang="ts">
  import WrenchIcon from 'phosphor-svelte/lib/WrenchIcon';
  import { tInternal } from '../i18n/t.js';

  interface Props {
    view: string;
    module: string;
  }

  let { view, module }: Props = $props();

  const viewLabel = $derived(view.split('_').map((w) => w.charAt(0).toUpperCase() + w.slice(1)).join(' '));
</script>

<div class="dt-not-built">
  <WrenchIcon aria-hidden="true" size="16" weight="regular" color="var(--text-dim)" />
  <p class="dt-not-built__title">{tInternal('dovetail.notbuilt.title', { view: viewLabel })}</p>
  <p class="dt-not-built__body">{tInternal('dovetail.notbuilt.body', { module })}</p>
</div>

<style>
  .dt-not-built {
    display: grid;
    grid-template-columns: auto minmax(0, 1fr);
    column-gap: var(--space-2);
    row-gap: var(--space-1);
    align-items: center;
    padding: var(--space-3) var(--space-4);
    border: 1px dashed color-mix(in srgb, var(--text-dim) 35%, transparent);
    border-radius: var(--corner-lg);
    background: transparent;
  }
  .dt-not-built :global(svg) {
    grid-column: 1;
    grid-row: 1;
  }
  .dt-not-built__title {
    grid-column: 2;
    grid-row: 1;
    margin: 0;
    font-size: var(--type-sm);
    font-weight: var(--weight-semibold);
    color: var(--text-dim);
  }
  .dt-not-built__body {
    grid-column: 2;
    grid-row: 2;
    margin: 0;
    font-size: var(--type-sm);
    color: var(--text-dim);
  }
</style>
