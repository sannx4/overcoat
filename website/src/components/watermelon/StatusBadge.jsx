// Adapted from Watermelon UI badge-2 registry example. See THIRD_PARTY.md.
import { Badge } from '../base-ui/Badge.tsx';
export default function StatusBadge({state}) {
  return <Badge variant="secondary" className={'state-badge state-' + state.toLowerCase()}><span className="status-dot"/>{state}</Badge>;
}
