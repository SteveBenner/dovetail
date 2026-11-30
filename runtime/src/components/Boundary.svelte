<script lang="ts">
  import type { Snippet } from 'svelte';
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
</script>

{#if entry}
  <Failure tone="warning" {name} stage={entry.stage} message={entry.reason} {...fallback} {...contained} />
{:else}
  <svelte:boundary onerror={report}>
    {@render children()}
    {#snippet failed(error, reset)}
      <Failure tone="danger" {name} message={reason(error)} retry={reset} {...fallback} {...crashed} />
    {/snippet}
  </svelte:boundary>
{/if}
