<script lang="ts">
  import TrayIcon from 'phosphor-svelte/lib/TrayIcon';
  import Button from './Button.svelte';
  import { tInternal } from '../i18n/t.js';

  interface Props {
    title?: string;
    body?: string;
    action?: { label: string; onclick: () => void };
  }

  let { title = '', body = '', action }: Props = $props();
</script>

<div class="dt-state">
  <TrayIcon aria-hidden="true" size="16" weight="regular" color="var(--text-dim)" />
  <p class="dt-state__title">{title || tInternal('dovetail.empty.title')}</p>
  {#if body}
    <p class="dt-state__body">{body}</p>
  {/if}
  {#if action}
    <Button variant="secondary" size="sm" onclick={action.onclick}>{action.label}</Button>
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
