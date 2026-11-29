import 'draw_round.dart';

enum Control { vibration, retry, privacy }

/// 管理物理触点，包括超出上限的手指以及结果产生后的触摸。
/// 控件手势期间暂停抽选交互，直到所有触点都抬起为止。
class GameSession {
  GameSession({DrawRound? round}) : round = round ?? DrawRound();
  final DrawRound round;
  final Set<int> _contacts = {};
  int? _controlPointer;
  Control? _armedControl;
  bool _controlGesture = false;
  bool haptics = true;

  bool get allReleased => _contacts.isEmpty;
  bool get canRetry => canActivate(Control.retry);
  bool get canOpenPrivacy => canActivate(Control.privacy);

  bool canActivate(Control control) =>
      allReleased && (control != Control.retry || round.isFinished);

  /// 浮层上的触点无法加入抽选或激活界面控件，即使在按住期间浮层关闭也不行，
  /// 须等全部触点抬起后才恢复游戏交互。
  void overlayDown(int id) {
    if (!_contacts.add(id)) return;
    _armedControl = null;
    _controlGesture = true;
  }

  bool down(int id, double x, double y, Duration now, {Control? control}) {
    if (_contacts.contains(id)) return false;
    final canArm = control != null && canActivate(control);
    _contacts.add(id);
    if (control != null) {
      if (canArm) {
        _controlGesture = true;
        _controlPointer = id;
        _armedControl = control;
      } else {
        _armedControl = null;
      }
      return false;
    }
    _armedControl = null;
    if (_controlGesture) return false;
    return round.join(id, x, y, now);
  }

  void move(int id, double x, double y, {Control? control}) {
    if (_controlPointer == id && control != _armedControl) _armedControl = null;
    if (!_controlGesture) round.move(id, x, y);
  }

  Control? up(int id, Duration now, {Control? control}) {
    if (!_contacts.remove(id)) return null;
    if (!_controlGesture) round.leave(id, now);
    Control? activated;
    if (id == _controlPointer && allReleased && control == _armedControl) {
      if (_armedControl != null) activated = activateControl(_armedControl!);
    }
    if (allReleased) _clearControl();
    return activated;
  }

  // 平台取消事件会使未完成的当前轮整体失效；已出结果保持不变，仍按住的触点须全部抬起后才可重试。
  void cancel(int id) {
    if (!_contacts.remove(id)) return;
    if (!round.isFinished) round.reset();
    _armedControl = null;
    _controlGesture = !allReleased;
    if (allReleased) _clearControl();
  }

  void suspend() {
    _contacts.clear();
    _clearControl();
    if (!round.isFinished) round.reset();
  }

  void retry() {
    activateControl(Control.retry);
  }

  void toggleHaptics() {
    activateControl(Control.vibration);
  }

  /// 无障碍语义操作与完整物理点击共用相同的可用条件。
  /// 页面跳转由 UI 处理；打开隐私说明不会重置当前轮状态。
  Control? activateControl(Control control) {
    if (!canActivate(control)) return null;
    if (control == Control.retry) round.reset();
    if (control == Control.vibration) haptics = !haptics;
    return control;
  }

  void _clearControl() {
    _controlPointer = null;
    _armedControl = null;
    _controlGesture = false;
  }
}
