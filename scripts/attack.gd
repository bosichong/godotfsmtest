# Attack.gd (附加到 Attack 节点, 继承 State.gd)
extends State
class_name Attack

# 计时器，用于判断攻击动画是否播放完毕
var attack_timer: Timer = Timer.new()
var is_finished: bool = false # 标记动画是否结束

func _ready() -> void:
    # 设置计时器并在超时后调用 _on_attack_timeout
    add_child(attack_timer)
    attack_timer.one_shot = true
    attack_timer.autostart = false
    attack_timer.timeout.connect(_on_attack_timeout)

func enter() -> void:
    
    actor.velocity.x = 0 #行走时攻击，暂停行走
    anim_sprite.play('attack')
    is_finished = false
    
    # 假设攻击动画持续 0.5 秒，启动计时器
    # 🎯 注意：更健壮的做法是使用 anim_sprite.get_animation_length("attack")
    attack_timer.start(0.5) 
    
    # 🎯 启用攻击判定 HitBox (假设 actor 有一个 HitBox 节点)
    # var hitbox = actor.get_node("HitBox") 
    # if hitbox:
    #     hitbox.monitoring = true

func exit() -> void:
    # 🎯 禁用攻击判定 HitBox
    # var hitbox = actor.get_node("HitBox")
    # if hitbox:
    #     hitbox.monitoring = false
    
    attack_timer.stop() # 确保退出时停止计时

func physics_update(delta: float) -> void:
    # 1. 状态转换逻辑
    if is_finished:
        # 攻击完成后，检查是否有移动输入
        var direction = Input.get_axis("move_left", "move_right")
        
        if direction != 0:
            transitioned.emit(name, "Move")
        else:
            transitioned.emit(name, "Idle")
        return
        
    # 2. 应用重力，防止角色在攻击时从边缘掉落
    if not actor.is_on_floor():
        actor.velocity.y += ProjectSettings.get_setting("physics/2d/default_gravity") * delta
    
    actor.move_and_slide()

# 计时器超时函数
func _on_attack_timeout() -> void:
    is_finished = true
