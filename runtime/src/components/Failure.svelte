<script module lang="ts">
  let failureSeq = 0;
</script>

<script lang="ts">
  import type { Snippet } from 'svelte';
  import WarningOctagonIcon from 'phosphor-svelte/lib/WarningOctagonIcon';
  import WarningIcon from 'phosphor-svelte/lib/WarningIcon';
  import ArrowClockwiseIcon from 'phosphor-svelte/lib/ArrowClockwiseIcon';
  import Button from './Button.svelte';
  import { tInternal } from '../i18n/t.js';

  interface Props {
    name: string;
    message: string;
    tone?: 'danger' | 'warning';
    stage?: string;
    title?: string;
    retry?: () => void;
    retryLabel?: string;
    children?: Snippet;
    class?: string;
    [key: string]: unknown;
  }

  let {
    name,
    message,
    tone = 'danger',
    stage,
    title,
    retry,
    retryLabel,
    children,
    class: className = '',
    ...rest
  }: Props = $props();

  failureSeq += 1;
  const titleId = `dt-failure-${failureSeq}-title`;

  const resolvedTitle = $derived(
    title ?? (tone === 'danger' ? tInternal('dovetail.failure.crashed_title') : tInternal('dovetail.failure.build_title'))
  );
</script>

<section
  class={['dt-failure', `dt-failure--${tone}`, className]}
  role={tone === 'danger' ? 'alert' : 'status'}
  aria-labelledby={titleId}
  {...rest}
>
  {#if tone === 'danger'}
    <WarningOctagonIcon aria-hidden="true" size="16" weight="regular" class="dt-failure__icon" />
  {:else}
    <WarningIcon aria-hidden="true" size="16" weight="regular" class="dt-failure__icon" />
  {/if}
  <p class="dt-failure__title" id={titleId}>{resolvedTitle}</p>
  <p class="dt-failure__meta"><span class="dt-failure__name">{name}</span>{#if stage}<span class="dt-failure__stage">{stage}</span>{/if}<span class="dt-failure__reason" title={message}>{message}</span></p>
  {#if children}
    <div class="dt-failure__extra">{@render children()}</div>
  {/if}
  {#if retry}
    <div class="dt-failure__action">
      <Button variant="secondary" size="sm" onclick={retry}>
        <ArrowClockwiseIcon aria-hidden="true" size="16" weight="regular" />
        {retryLabel ?? tInternal('dovetail.error.retry')}
      </Button>
    </div>
  {/if}
</section>

<style>
  .dt-failure {
    --tone: var(--danger);
    display: grid;
    grid-template-columns: auto minmax(0, 1fr) auto;
    align-items: center;
    column-gap: var(--space-2);
    row-gap: var(--space-1);
    min-inline-size: 0;
    container-type: inline-size;
    padding: var(--space-4);
    background: color-mix(in srgb, var(--tone) 6%, var(--surface-2));
    border: 1px solid color-mix(in srgb, var(--tone) 40%, var(--border));
    border-radius: var(--corner-lg);
    color: var(--text);
  }
  .dt-failure--warning {
    --tone: var(--warning);
  }
  .dt-failure :global(.dt-failure__icon) {
    grid-column: 1;
    grid-row: 1;
    color: var(--tone);
  }
  .dt-failure__title {
    grid-column: 2;
    grid-row: 1;
    margin: 0;
    min-block-size: calc(var(--space-1) * 7);
    display: flex;
    align-items: center;
    font-size: var(--type-sm);
    line-height: var(--type-sm-leading);
    font-weight: var(--weight-semibold);
  }
  .dt-failure__action {
    grid-column: 3;
    grid-row: 1;
  }
  .dt-failure__meta {
    grid-column: 2 / 4;
    grid-row: 2;
    margin: 0;
    display: flex;
    flex-wrap: wrap;
    column-gap: var(--space-2);
    min-inline-size: 0;
    font-family: var(--family-mono);
    font-size: var(--type-xs);
    line-height: var(--type-xs-leading);
    color: var(--text-dim);
  }
  .dt-failure__name {
    flex: none;
    color: var(--text);
  }
  .dt-failure__stage {
    flex: none;
  }
  .dt-failure__reason {
    flex: 1 1 auto;
    min-inline-size: 0;
    display: -webkit-box;
    -webkit-box-orient: vertical;
    -webkit-line-clamp: 3;
    line-clamp: 3;
    overflow: hidden;
    overflow-wrap: anywhere;
  }
  .dt-failure__extra {
    grid-column: 2 / 4;
    grid-row: 3;
    font-size: var(--type-sm);
    line-height: var(--type-sm-leading);
    color: var(--text-dim);
  }
  @container (max-width: 400px) {
    .dt-failure__action {
      grid-column: 2 / 4;
      grid-row: auto;
      justify-self: start;
    }
  }
</style>
