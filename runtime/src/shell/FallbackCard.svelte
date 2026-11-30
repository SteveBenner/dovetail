<script lang="ts">
  import Failure from '../components/Failure.svelte';
  import { tInternal } from '../i18n/t.js';

  interface Props {
    module: string;
    summary: string;
    parked: boolean;
    onreload: () => void;
  }

  let { module, summary, parked, onreload }: Props = $props();
</script>

<Failure
  name={module}
  title={tInternal('dovetail.fallback.title', { module })}
  message={summary}
  retry={parked ? undefined : onreload}
  retryLabel={tInternal('dovetail.fallback.reload')}
  class="dt-fallback"
>
  {#if parked}
    <p class="dt-fallback__parked">{tInternal('dovetail.fallback.parked')}</p>
  {/if}
</Failure>

<style>
  .dt-fallback__parked {
    margin: 0;
  }
</style>
