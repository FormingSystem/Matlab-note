function [alarmTime, streak] = first_alarm(t, c)
%FIRST_ALARM 连续两帧码值至少为 3，记录首次触发时刻和逐帧计数。
% 基础 MATLAB R2026b。两列均为 N×1 double，t 的单位是秒，-1 为故障码。
% SPDX-License-Identifier: Apache-2.0
    validateattributes(t, {'double'}, {'column','nonempty','real','finite','increasing'});
    validateattributes(c, {'double'}, {'size',size(t),'real','finite','integer','>=',-1});

    alarmTime = NaN;         % 还没有触发，不能用 0 秒表示
    count = 0;               % 读第一帧前，连续达标帧数为 0
    streak = zeros(size(c));
    for k = 1:numel(c)
        if c(k) >= 3
            count = count + 1;
        else
            count = 0;       % 低码和故障都会打断连续性
        end
        streak(k) = count;
        if count == 2 && isnan(alarmTime)
            alarmTime = t(k);
        end
    end
end
