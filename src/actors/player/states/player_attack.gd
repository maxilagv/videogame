class_name PlayerAttack
extends PlayerState

# This state might just trigger the shoot and exit immediately if we can shoot while moving.
# Since it's a "Twin Stick" shooter (Isaac), shooting is often concurrent with moving.
# IF we want "Stop to shoot" (like Resident Evil), this is a state.
# IF we want "Run and Gun", shooting should be handled in Move/Idle (parallel) OR a hierarchical state machine.
# However, the user asked for "AttackState" in the FSM list.
# Assumption: Brief pause or animation lock, OR just a logical state handling the trigger.
# FOR NOW: I will implement it as a "Shot" that happens.

# Actually, typically in Isaac clones, you shoot WHILE moving.
# So "PlayerAttack" state might be for "Active Item Use" or "Special Ability".
# But for the requested "Basic Shoot", let's make it a quick state for valid "Action" feel, 
# or maybe we should modify Move/Idle to check for shoot?
# User prompt: "IdleState, MoveState, DashState, AttackState"
# "AttackState" implies exclusive state. Maybe for a melee attack or strong spell?
# Let's implement it as a quick "Fire" state (maybe 0.1s) to allow animation trigger.

var _duration: float = 0.1
var _timer: float = 0.0

func enter() -> void:
    super.enter()
    _timer = _duration
    if player.weapon_handler:
        player.weapon_handler.shoot(player.global_position, Vector2.RIGHT.rotated(player.rotation))

func physics_update(delta: float) -> void:
    _timer -= delta
    # Allow movement during attack? If yes, we need code here.
    # Let's say we freeze for 0.1s for "Impact" feel.
    player.velocity_component.decelerate(delta) # Friction
    
    if _timer <= 0:
        transitioned.emit(self, "Idle")
