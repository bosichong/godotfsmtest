# Idle.gd (附加到 Idle 节点, 继承 State.gd)

class_name Idle 
extends State

#新增：定义跳跃速度常量
const JUMP_VELOCITY = -450.0 # 负值表示向上运动
# Godot 4 默认重力加速度（方便计算）
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

func enter() -> void:
    # 在进入空闲状态时，确保移动速度为0
    actor.velocity.x = 0
    # 播放 Idle 动画 (假设 actor 有一个 AnimationPlayer 节点)
    anim_sprite.play("idle")

func physics_update(delta: float) -> void:
    var direction = Input.get_axis("move_left", "move_right")
    
    # --- 转换逻辑 ---
    
    # 1. 如果有移动输入，转换到 Move 状态
    if direction != 0:
        transitioned.emit(name, "Move")
        return
        
    # 2. 如果有跳跃输入，转换到 Jump 状态
    if Input.is_action_just_pressed("jump"):
        
        # ⚠️ 关键修正：在转换之前，赋予角色向上的速度
        actor.velocity.y = JUMP_VELOCITY 
        
        transitioned.emit(name, "Jump")
        return
    # 3. 攻击
    if Input.is_action_just_pressed("attack"):
        transitioned.emit(name,"Attack")
        return
        
    # 3. 在 Idle 状态下保持重力和移动
    # 仅施加重力（如果角色站在一个活动的平台上，或者检测到不再贴地）
    if not actor.is_on_floor():
        # 这里应该转换到 Fall 状态，但如果只是施加重力，确保使用正确的重力值
        actor.velocity.y += gravity * delta # 使用常量 gravity 更准确
        # 注意：如果角色还在 Idle 状态且 velocity.y > 0，它应该转换到 Fall 状态
        
    actor.move_and_slide()
