# State.gd
class_name State 
extends Node

# 信号：用于通知状态机进行状态转换
signal transitioned(state_name, new_state_name)

# 对拥有这个状态机的角色的引用（例如：Player）
var actor: CharacterBody2D
var anim_sprite: AnimatedSprite2D

# 1. 状态被进入时调用
func enter() -> void:
    pass

# 2. 状态被退出时调用
func exit() -> void:
    pass

# 3. 在 _process (每帧) 中调用
func update(delta: float) -> void:
    pass

# 4. 在 _physics_process (物理帧) 中调用
func physics_update(delta: float) -> void:
    pass
