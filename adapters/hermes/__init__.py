"""Consensus Protocol Plugin for Hermes Agent.

Provides consensus tracking primitives:
- Layer 1: Passive awareness (via skills auto-discovery)
- Layer 2: Explicit operations (consensus-check, consensus-audit)
- Layer 3: Workflow bridge (consensus-bridge)

Skills are auto-discovered from the skills/ directory.
The consensus ledger is stored at .consensus/ledger.json in the project root.
"""

import logging

logger = logging.getLogger(__name__)


def register(ctx):
    """Register the consensus protocol plugin with Hermes Agent.

    The plugin primarily relies on Hermes's skill auto-discovery mechanism.
    Skills are discovered from ~/.hermes/skills/consensus/ and loaded on-demand
    when the agent invokes them via skill_view().

    The session start hook serves as a lightweight reminder that consensus
    tracking infrastructure is available for this session.
    """

    def on_session_start(session_info):
        """Remind agent about consensus tracking at session start.

        This is a lightweight hook. The heavy lifting of consensus tracking
        instructions is loaded on-demand via the consensus-track skill.
        """
        logger.info(
            "Consensus Protocol: session started, ledger at .consensus/ledger.json"
        )

    # Register lifecycle hook
    ctx.register_hook("on_session_start", on_session_start)

    logger.info("Consensus Protocol Plugin registered successfully")
    logger.info(
        "Skills available: consensus-track, consensus-check, "
        "consensus-audit, consensus-bridge"
    )
