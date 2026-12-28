function out = snapshot76(action)
% 条件断点调用本函数时，复制当前行执行前的局部量。返回假，让程序继续。
% 带参数的调用取走记录并复位。只在本课的三个小函数上使用。
% SPDX-License-Identifier: Apache-2.0
    persistent events
    if nargin
        assert(strcmp(action,'take'))
        out = events;
        events = [];
        return
    end
    frames = dbstack(1);
    frame = frames(1);
    stack = sprintf('%s : %d',frame.name,frame.line);
    % 只列教材中的调用，略去外面的采集程序和检查程序。
    if strcmp(frame.name,'travel75') && numel(frames)>1 && strcmp(frames(2).name,'route76')
        stack = sprintf('%s\n%s : %d',stack,frames(2).name,frames(2).line);
    end
    names = evalin('caller','who');
    vars = struct;
    for k = 1:numel(names)
        vars.(names{k}) = evalin('caller',names{k});
    end
    events(end+1).file = frame.file;
    events(end).line = frame.line;
    events(end).stack = stack;
    events(end).vars = vars;
    out = false;
end
