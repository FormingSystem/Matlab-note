% 第 7 章 7.6。在独立会话的 examples 目录运行，保留本来就有的断点。
% SPDX-License-Identifier: Apache-2.0
check_records()

function check_records()
    before = dbstatus;
    disp('条件断点只采集行前状态。记录略去采集程序，不包含桌面按钮或切换工作区的操作。')
    check_alarm()
    [items,results] = debug_records();
    assert(isequal(results,[3 3000;1 1000;-3 -3000]))
    ends = [1 4;0 1;4 1];
    for n = 1:numel(items)
        item = items(n);
        k = ceil(n/5);
        j = mod(n-1,5)+1;
        lines = splitlines(item.code);
        fprintf('\n%s\n%s\n%s\n',item.label,item.input,strrep(item.stack,newline,' <- '))
        fprintf('待执行　%s\n%s\n',strtrim(lines{item.line}),item.values)
        if j==1
            assert(endsWith(item.values,'d = -1'))
        elseif j==4
            assert(endsWith(item.values,sprintf('left = %g\nright = %g',ends(k,:))))
            assert(strcmp(item.stack,sprintf('travel75 : 4\nroute76 : 3')))
        elseif j==5
            assert(endsWith(item.values,sprintf('d = %g',results(k,1))))
            fprintf('返回后　[d mm] = %s\n',mat2str(results(k,:)))
        end
    end
    p = [0 1 4];
    s = @(t) t.^2;
    direct = [travel75(s,1,2) travel75(p,1,2)];
    assert(isequal(direct,[3 1]))
    fprintf('直接调用　位置函数和采样数组分别得到 %g 米和 %g 米\n',direct)
    assert(isequaln(dbstatus,before),'请核对运行前后的断点。')
    disp('DEBUG_OK records=15')
end

function check_alarm()
    home = fileparts(mfilename('fullpath'));
    folder = fullfile(fileparts(fileparts(fileparts(home))),'review','P08_functions');
    original = path;
    restore = onCleanup(@() path(original)); %#ok<NASGU>
    addpath(folder)
    assert(strcmp(which('first_alarm'),fullfile(folder,'first_alarm.m')))
    assert(isempty(dbstatus('first_alarm')),'请在独立练习会话运行，保留已有断点。')
    sample_alarm()
end

function sample_alarm()
    guard = onCleanup(@reset_alarm); %#ok<NASGU>
    snapshot76('take');
    dbstop in first_alarm at 13 if snapshot76()
    dbstop in first_alarm at 15 if snapshot76()
    dbstop in first_alarm at 17 if snapshot76()
    t = [0;1;2;3;5];
    for c = {[1;3;-1;5;7],[3;3;3;3;3]}
        [alarmTime,streak] = first_alarm(t,c{1});
        events = snapshot76('take');
        fprintf('\nfirst_alarm　t = %s　c = %s\n',mat2str(t),mat2str(c{1}))
        disp('行号   k   t(k)   c(k)   count   streak(k)   alarmTime')
        for event = events
            v = event.vars;
            fprintf('%4d %3d %6g %6g %7g %11g %11g\n',event.line,v.k, ...
                v.t(v.k),v.c(v.k),v.count,v.streak(v.k),v.alarmTime)
        end
        fprintf('返回后　alarmTime = %g　streak = %s\n',alarmTime,mat2str(streak))
        if c{1}(1)==1
            assert(alarmTime==5 && isequal(streak,[0;1;0;1;2]))
            assert(isequal([events.line],[15 17 13 17 15 17 13 17 13 17]))
            assert(events(5).vars.count==1 && events(6).vars.count==0)
            assert(events(9).vars.k==5 && events(9).vars.count==1 && isnan(events(9).vars.alarmTime))
        else
            assert(alarmTime==1 && isequal(streak,(1:5)') && ~any([events.line]==15))
        end
    end
    [alarmTime,streak] = first_alarm(t,[3;3;-1;3;3]);
    events = snapshot76('take');
    single = events([events.line]==15);
    assert(isscalar(single) && single.vars.k==3 && single.vars.count==2)
    assert(alarmTime==1 && isequal(streak,[1;2;0;1;2]))
    fprintf('D1　第 15 行 k=%d count=%d，返回 %g 秒和 %s\n', ...
        single.vars.k,single.vars.count,alarmTime,mat2str(streak))
    dbclear in first_alarm at 13
    dbclear in first_alarm at 15
    dbclear in first_alarm at 17
    dbstop in first_alarm at 13 if k==5&&snapshot76()
    first_alarm(t,[1;3;-1;5;7]);
    hit = snapshot76('take');
    assert(isscalar(hit) && hit.line==13 && hit.vars.k==5 && hit.vars.count==1)
    fprintf('仅记录第 5 帧　第 %d 行 k=%d count=%d\n',hit.line,hit.vars.k,hit.vars.count)
    dbclear in first_alarm at 13
    dbstop in first_alarm at 13 if k==3&&snapshot76()
    first_alarm(t,[1;3;-1;5;7]);
    wrongBranch = snapshot76('take');
    assert(isempty(wrongBranch))
    fprintf('第 3 帧经过第 13 行的次数　%d\n',numel(wrongBranch))
end

function reset_alarm()
    points = dbstatus('first_alarm');
    for line = [points.line]
        dbclear('in','first_alarm','at',num2str(line))
    end
    snapshot76('take');
end
