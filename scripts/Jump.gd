# Jump.gd (附加到 Jump 节点, 继承 State.gd)

class_name Jump 
extends State

# 假设玩家的移动速度（在空中仍可控制）
const AIR_SPEED = 200.0
const ACCELERATION = 15.0 # 空中控制力

# Godot 4 默认重力加速度
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity") 

func enter() -> void:
    # 在进入 Jump 状态时，可以播放跳跃动画
    anim_sprite.play("jump")
    
    # 注意：actor.velocity.y = JUMP_VELOCITY 这一行通常在触发跳跃的状态（如 Idle 或 Move）中设置
    # 以便立即获得跳跃力。

func exit() -> void:
    pass

func physics_update(delta: float) -> void:
    var direction = Input.get_axis("move_left", "move_right")

    # --- 1. 运动和重力处理 ---
    
    # 持续应用重力
    actor.velocity.y += gravity * delta
    
    # 空中移动控制 (使用 move_toward 实现平滑控制)
    if direction:
        var target_x = direction * AIR_SPEED
        actor.velocity.x = move_toward(actor.velocity.x, target_x, ACCELERATION)
    else:
        # 空中无输入时，缓慢减速
        actor.velocity.x = move_toward(actor.velocity.x, 0, ACCELERATION * 0.5)


    # --- 2. 状态转换逻辑 ---
    
    # A. 转换到落地状态 (Idle 或 Move)
    if actor.is_on_floor():
        # 播放落地动画 (如果需要)
        
        # 检查落地时是否有水平输入
        if direction != 0:
            transitioned.emit(name, "Move")
        else:
            transitioned.emit(name, "Idle")
        return
        
    # 攻击
    if Input.is_action_just_pressed("attack"):
        transitioned.emit(name,"Attack")
        return
        
    # B. （可选）如果在空中按下攻击，可以转换到 AirAttack 状态
    # if Input.is_action_just_pressed("attack"):
    #     transitioned.emit(name, "AirAttack")
    #     return

    # 执行 Godot 的移动函数
    actor.move_and_slide()
