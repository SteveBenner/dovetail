<script lang="ts">
  import type { Snippet } from 'svelte';
  import { getContext } from 'svelte';
  import { HEADING_CONTEXT } from '../shell/heading-context.js';

  interface Props {
    title?: string;
    tone?: 'default' | 'accent' | 'warning' | 'danger';
    children?: Snippet;
  }

  let { title = '', tone = 'default', children }: Props = $props();

  const slotLevel = getContext<number>(HEADING_CONTEXT) ?? 2;
  const headingTag = `h${Math.min(6, slotLevel + 1)}`;
</script>

<section class="dt-card dt-card--{tone}">
  {#if title}
    <svelte:element this={headingTag} class="dt-card__title">{title}</svelte:element>
  {/if}
  {@render children?.()}
</section>

<style>
  .dt-card {
    display: flex;
    flex-direction: column;
    gap: var(--space-3);
    background: var(--card-bg, var(--surface-2));
    border: 1px solid var(--card-border, var(--border));
    border-radius: var(--card-radius, var(--corner-lg));
    padding: var(--card-padding, var(--space-4));
  }
  .dt-card__title {
    margin: 0;
    font-size: var(--type-sm);
    line-height: var(--type-sm-leading);
    font-weight: var(--weight-semibold);
    color: var(--text);
  }
  .dt-card--accent {
    border-color: color-mix(in srgb, var(--accent) 50%, var(--card-border, var(--border)));
  }
  .dt-card--warning {
    border-color: color-mix(in srgb, var(--warning) 50%, var(--card-border, var(--border)));
  }
  .dt-card--danger {
    border-color: color-mix(in srgb, var(--danger) 50%, var(--card-border, var(--border)));
  }
</style>
