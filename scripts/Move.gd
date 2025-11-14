# Move.gd (附加到 Move 节点, 继承 State.gd)

class_name Move 
extends State

# 假设玩家的移动速度
const SPEED = 200.0
const JUMP_VELOCITY = -500.0 # 假设跳跃速度

# Godot 4 默认重力加速度
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity") 

func enter() -> void:
    # 可以在这里播放 Run 动画
     anim_sprite.play("move")

func exit() -> void:
    # 可以在这里停止 Run 动画或切换到 Idle 动画
    pass

func physics_update(delta: float) -> void:
    var direction = Input.get_axis("move_left", "move_right")

    # --- 1. 运动和重力处理 ---
    # 应用重力
    if not actor.is_on_floor():
        actor.velocity.y += gravity * delta
    # 水平移动
    if direction:
        actor.velocity.x = direction * SPEED
        # 关键修正：动画翻转逻辑
        if direction < 0:
            # 向左移动，水平翻转为 true
            anim_sprite.flip_h = true
        elif direction > 0:
            # 向右移动，水平翻转为 false
            anim_sprite.flip_h = false
    else:
        # 如果没有输入，让角色减速 (略)
        actor.velocity.x = move_toward(actor.velocity.x, 0, 20)
    
    
    # --- 2. 状态转换逻辑 ---
    
    # A. 转换到 Idle (空闲)
    if direction == 0 and actor.is_on_floor():
        # 停止输入，且在地面上
        transitioned.emit(name, "Idle")
        return

    # B. 转换到 Jump (跳跃)
    if actor.is_on_floor() and Input.is_action_just_pressed("jump"):
        actor.velocity.y = JUMP_VELOCITY
        transitioned.emit(name, "Jump")
        return
    
    # 3. 攻击
    if Input.is_action_just_pressed("attack"):
        transitioned.emit(name,"Attack")
        return
    # 执行 Godot 的移动函数
    actor.move_and_slide()
