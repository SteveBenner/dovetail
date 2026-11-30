<script lang="ts">
  interface Props {
    checked?: boolean;
    label?: string;
  }

  let { checked = $bindable(false), label = '' }: Props = $props();
</script>

<span class="dt-switch">
  <button
    type="button"
    role="switch"
    aria-checked={checked}
    aria-label={label}
    class="dt-switch__track"
    class:dt-switch__track--on={checked}
    onclick={() => (checked = !checked)}
  >
    <span class="dt-switch__thumb"></span>
  </button>
  {#if label}
    <span class="dt-switch__label">{label}</span>
  {/if}
</span>

<style>
  .dt-switch {
    display: inline-flex;
    align-items: center;
    gap: var(--space-2);
    min-height: calc(var(--space-1) * 6);
  }
  .dt-switch__track {
    position: relative;
    box-sizing: border-box;
    width: calc(var(--space-1) * 10);
    height: calc(var(--space-1) * 6);
    padding: 0;
    border-radius: var(--corner-full);
    border: 1px solid var(--border-strong);
    background: var(--surface-3);
    cursor: pointer;
    transition: background-color var(--motion-fast) var(--motion-ease), border-color var(--motion-fast) var(--motion-ease);
  }
  .dt-switch__track--on {
    background: var(--primary-bg, var(--accent));
    border-color: var(--primary-border, var(--primary-bg, var(--accent)));
  }
  .dt-switch__track:focus-visible {
    outline: 2px solid var(--focus, var(--accent));
    outline-offset: 2px;
  }
  .dt-switch__thumb {
    position: absolute;
    top: calc(var(--space-1) - 1px);
    left: calc(var(--space-1) - 1px);
    width: calc(var(--space-1) * 4);
    height: calc(var(--space-1) * 4);
    border-radius: var(--corner-full);
    background: var(--border-strong);
    transition: transform var(--motion-fast) var(--motion-ease), background-color var(--motion-fast) var(--motion-ease);
  }
  .dt-switch__track--on .dt-switch__thumb {
    background: var(--primary-fg, var(--accent-contrast));
    transform: translateX(calc(var(--space-1) * 4));
  }
  .dt-switch__label {
    font-size: var(--type-sm);
    color: var(--text);
  }
</style>
