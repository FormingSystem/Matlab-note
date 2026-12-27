% 每轮先给 enabled、ready 和 v 赋值。v 为空或装有整数原码。
% SPDX-License-Identifier: Apache-2.0
blocked = ~(enabled && ready);
retry = ~blocked && (isempty(v) || v(1) < 3 || v(1) > 255);
accept = ~blocked && ~retry;
[blocked retry accept]
