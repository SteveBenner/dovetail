<script lang="ts">
  import type { Snippet } from 'svelte';
  import Tooltip from './Tooltip.svelte';

  interface Props {
    variant?: 'primary' | 'secondary' | 'ghost' | 'danger';
    size?: 'sm' | 'md';
    disabled?: boolean;
    reason?: string;
    loading?: boolean;
    onclick?: (event: MouseEvent) => void;
    children?: Snippet;
    [key: string]: unknown;
  }

  let {
    variant = 'secondary',
    size = 'md',
    disabled = false,
    reason = '',
    loading = false,
    onclick,
    children,
    ...rest
  }: Props = $props();

  function handleClick(event: MouseEvent) {
    if (disabled || loading) {
      event.preventDefault();
      return;
    }
    onclick?.(event);
  }
</script>

{#snippet buttonEl()}
  <button
    type="button"
    class="dt-button dt-button--{variant} dt-button--{size}"
    class:dt-button--loading={loading}
    aria-disabled={disabled}
    aria-busy={loading}
    onclick={handleClick}
    {...rest}
  >
    <span class="dt-button__label">{@render children?.()}</span>
  </button>
{/snippet}

{#if disabled && reason}
  <Tooltip text={reason} trigger={buttonEl} />
{:else}
  {@render buttonEl()}
{/if}

<style>
  .dt-button {
    position: relative;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    gap: var(--space-2);
    border-radius: var(--corner-md);
    border: 1px solid transparent;
    white-space: nowrap;
    font-family: var(--family-sans);
    font-weight: var(--weight-medium);
    cursor: pointer;
    transition: background-color var(--motion-fast) var(--motion-ease), border-color var(--motion-fast) var(--motion-ease),
      color var(--motion-fast) var(--motion-ease);
  }
  .dt-button:focus-visible {
    outline: 2px solid var(--focus, var(--accent));
    outline-offset: 2px;
  }
  .dt-button--md {
    height: calc(var(--space-1) * 8);
    padding-inline: var(--space-3);
    font-size: var(--type-sm);
    line-height: var(--type-sm-leading);
  }
  .dt-button--sm {
    height: calc(var(--space-1) * 7);
    padding-inline: var(--space-3);
    font-size: var(--type-sm);
    line-height: var(--type-sm-leading);
  }
  .dt-button--primary {
    background: var(--primary-bg, var(--accent));
    color: var(--primary-fg, var(--accent-contrast));
    border-color: var(--primary-border, var(--primary-bg, var(--accent)));
  }
  .dt-button--primary:hover {
    background: var(--primary-bg-hover, var(--accent-hover));
    color: var(--primary-fg-hover, var(--accent-contrast));
    border-color: var(--primary-bg-hover, var(--accent-hover));
  }
  .dt-button--secondary {
    background: var(--surface-3);
    color: var(--text);
    border-color: transparent;
  }
  .dt-button--secondary:hover {
    background: color-mix(in srgb, var(--surface-3) 88%, var(--text));
  }
  .dt-button--ghost {
    background: transparent;
    color: var(--text-dim);
  }
  .dt-button--ghost:hover {
    background: var(--surface-3);
    color: var(--text);
  }
  .dt-button--danger {
    background: color-mix(in srgb, var(--danger) 12%, transparent);
    color: var(--danger);
    border-color: color-mix(in srgb, var(--danger) 40%, transparent);
  }
  .dt-button--danger:hover {
    border-color: var(--danger);
  }
  .dt-button--secondary[aria-pressed='true'],
  .dt-button--secondary[aria-expanded='true'],
  .dt-button--ghost[aria-pressed='true'],
  .dt-button--ghost[aria-expanded='true'] {
    background: var(--surface-3);
    color: var(--text);
  }
  .dt-button[aria-disabled='true'],
  .dt-button[aria-disabled='true']:hover {
    background: var(--surface-3);
    color: var(--text-dim);
    border-color: transparent;
    cursor: not-allowed;
  }
  .dt-button__label {
    display: inline-flex;
    align-items: center;
    gap: var(--space-2);
  }
  .dt-button--loading {
    overflow: hidden;
  }
  .dt-button--loading::after {
    content: '';
    position: absolute;
    left: 0;
    bottom: 0;
    height: 2px;
    width: 40%;
    background: currentColor;
    animation: dt-button-loading calc(var(--motion-slow) * 4) var(--motion-ease) infinite;
  }
  @media (prefers-reduced-motion: reduce) {
    .dt-button--loading::after {
      animation: none;
      width: 100%;
      opacity: 0.4;
    }
  }
  @keyframes dt-button-loading {
    from {
      transform: translateX(-100%);
    }
    to {
      transform: translateX(250%);
    }
  }
</style>
