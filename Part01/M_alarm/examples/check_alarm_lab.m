function check_alarm_lab(folder)
% 逐节核对选择与运行回调。指定尚不存在的目录时，另存运行后的完整图窗。
% SPDX-License-Identifier: Apache-2.0
    arguments
        folder (1,:) char = ''
    end
    restorePath = alarm_helpers(); %#ok<NASGU>
    check_data_lab(@check_alarm_steps,@alarm_lab,'alarm',folder)
end
