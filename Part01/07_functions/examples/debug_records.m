function [items,results] = debug_records()
% 在三个输入下记录同一组行前状态。仅在本课两文件没有断点时采集。
% SPDX-License-Identifier: Apache-2.0
    home = fileparts(mfilename('fullpath'));
    for name = {'route76','travel75'}
        assert(strcmp(which(name{1}),fullfile(home,[name{1} '.m'])),'请先核对同名文件。')
        assert(isempty(dbstatus(name{1})),'请在独立练习会话运行，保留已有断点。')
    end
    guard = onCleanup(@reset_points); %#ok<NASGU>
    snapshot76('take');
    dbstop in route76 at 3 if snapshot76()
    dbstop in travel75 at 2 if snapshot76()
    dbstop in travel75 at 3 if snapshot76()
    dbstop in travel75 at 4 if snapshot76()
    dbstop in route76 at 4 if snapshot76()

    s = @(t) t.^2;
    p = [0 1 4];
    cases = {s,[1 2],'位置函数','s = @(t) t.^2;','s'
             p,[1 2],'采样数组','p = [0 1 4];','p'
             s,[2 1],'交换端点','s = @(t) t.^2;','s'};
    stages = {'准备调用','进入函数','起点已读','两端已读','已经返回'};
    results = zeros(3,2);
    for k = 1:3
        span = cases{k,2};
        [d,mm] = route76(cases{k,1},span);
        results(k,:) = [d mm];
        events = snapshot76('take');
        assert(isequal([events.line],[3 2 3 4 4]))
        inputText = sprintf('%s\n[d,mm] = route76(%s,%s);',cases{k,4},cases{k,5},mat2str(span));
        for j = 1:5
            n = (k-1)*5+j;
            row = events(j);
            title = sprintf('【%02d】%s　%s',n,cases{k,3},stages{j});
            [values,note] = explain(row,j,k);
            items(n) = struct('label',title,'file',row.file,'line',row.line, ...
                'code',strtrim(fileread(fullfile(home,row.file))), ...
                'stack',row.stack,'input',inputText,'values',values,'note',note); %#ok<AGROW>
        end
    end
end

function [values,note] = explain(row,j,k)
    v = row.vars;
    if j==1 || j==5
        assert(strcmp(row.file,'route76.m') && ~isfield(v,'mm'))
        values = sprintf('class(rule) = %s\nspan = %s\nd = %g',class(v.rule),mat2str(v.span),v.d);
        note = '第 3 行还没调用内层函数。外层的 d 仍是初值，mm 还没有赋值。';
        if j==5
            note = '内层已经返回。外层的 d 已更新，第 4 行还没有把米换算成毫米。';
        end
    else
        assert(strcmp(row.file,'travel75.m') && ~isfield(v,'d'))
        assert(isfield(v,'left')==(j>=3) && isfield(v,'right')==(j>=4))
        values = sprintf('class(pos) = %s\na = %g\nb = %g',class(v.pos),v.a,v.b);
        if j>=3, values = sprintf('%s\nleft = %g',values,v.left); end
        if j>=4, values = sprintf('%s\nright = %g',values,v.right); end
        notes = {'参数都已传入。第 2 行还没有求起点位置。'
                 '先看 pos 的类型。传进来的是数组，圆括号将取出指定下标的元素。'
                 '位置函数没有变。看 a 和 b，传入的起止时刻已经颠倒。'
                 '起点已经读出，终点还没有读。用第 3 行预测 right 的值。'
                 '两个位置都已读出。第 4 行还没有把差值写进本层的 d。'};
        if j==2
            note = notes{k};
        else
            note = notes{j+1};
        end
    end
end

function reset_points()
    dbclear in route76 at 3
    dbclear in route76 at 4
    dbclear in travel75 at 2
    dbclear in travel75 at 3
    dbclear in travel75 at 4
    snapshot76('take');
end
