function logText = check_graph203(folder)
% 逐节和整份运行，复查坐标、曲线、标记、图例和回显。指定新目录时导出各图。
% SPDX-License-Identifier: Apache-2.0
    arguments
        folder (1,:) char = ''
    end
    if ~isempty(folder)
        assert(~isfile(folder) && ~isfolder(folder),'请指定尚未使用的目录。')
        [ok,msg,id] = mkdir(folder);
        assert(ok && isempty(id),'无法新建导出目录。%s',msg)
    end
    restore = limits902_path(); %#ok<NASGU>
    here = fileparts(mfilename('fullpath'));
    source = fileread(fullfile(here,'graph203.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==19)
    logText = sprintf('第二篇 2.3　利用极限运算法则求极限\nMATLAB R%s，graph203.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,18);
    for n = 1:18
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        checkValues203(strjoin(lines(2:end),newline),n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:18,''),strjoin(outputs,newline)))
    fprintf('GRAPH203_OK sections=18\n')
end

function out = replay(source,sections,folder)
    entry = findall(groot,'Type','figure');
    previous = get(groot,'DefaultFigureVisible');
    restore = onCleanup(@() finish(entry,previous));
    set(groot,'DefaultFigureVisible','off')
    out = run_record_block(source);
    created = setdiff(findall(groot,'Type','figure'),entry);
    assert(numel(created)==numel(sections))
    [~,order] = sort([created.Number]);
    for i = 1:numel(sections)
        fig = created(order(i));
        n = sections(i);
        ax = findall(fig,'Type','axes');
        assert(~isempty(ax))
        for j = 1:numel(ax)
            assert(strcmp(ax(j).XAxisLocation,'origin') && strcmp(ax(j).YAxisLocation,'origin'))
            assert(~isempty(findall(ax(j),'Tag','xArrow')) && ~isempty(findall(ax(j),'Tag','yArrow')))
            assert(~isempty(ax(j).XLabel.String) && ~isempty(ax(j).YLabel.String))
        end
        if ~isempty(folder)
            file = fullfile(folder,sprintf('graph203_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        '1 -2 -1'
        '0.25 0.50'
        '2 0 2'
        '1 0'
        '-3 -2 -2'
        '112 0.006 0.35'
        '2 4 4 2'
        '-0.03 0.79243 0.03 0.80743'
        '-0.02 0.448112 0.02 0.446323'
        '0.1667 -0.0556 -0.0556 0.0556 0.3333 -0.2222 0.2222 0.2222'
        '-0.8 -1.43108 1.43108 0.8 1.75271 1.75271'
        '1.9 1 1 2.0 0 0 2.1 -1 1'
        '1 -1 1 -1 1.22e-16 1'
        '0.99 -2.99 1.00 NaN 1.01 3.01'
        '-1.1 1 3.21 -1.0 1 3.00 -0.9 0 1.21'
        '-1 2 2 1 -1 -2 2 -1'
        '0.50 1 0.75 2 1.00 3 1.25 2 1.50 1'
        '1.44 1.92 7.20'
    };
    assert(strcmp(regexprep(out,'\s+',' '),expected{n}))
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end

function checkValues203(source203,section203)
    entry203 = findall(groot,'Type','figure');
    old203 = get(groot,'DefaultFigureVisible');
    restore203 = onCleanup(@() finish(entry203,old203));
    set(groot,'DefaultFigureVisible','off')
    % 预先声明供下标 end 使用的名字，避免被解析成同名函数。
    x = 0; y = 0;
    evalc(source203);
    switch section203
        case 1  % 从两条线读出组合的极限
            assert(b.YData(2)==1 && c.YData(2)==-2 && c.YData(4)==-1 && isnan(c.XData(3)))
        case 2  % 孔点与另给的点值
            assert(y(201)==.25 && isnan(y(202)) && y(203)==.25)
        case 3  % 距离与方向
            assert(numel(findall(fig,'Type','axes'))==2 && isequal(abs(x-1),[2 0 2]))
        case 4  % 在一处接近同一高度
            assert(u(1)==0 && u(401)==2)
        case 5  % 最大整数函数的台阶
            assert(numel(findall(ax,'Type','line'))==18)
        case 6  % 振荡与平方包络
            assert(all(x~=0) && all(abs(y)<=b) && numel(x)==112)
        case 7  % 两条折线上的标记
            assert(isequal(p.XData,[-3 -2 1 3 5]) && isequal(p.YData,[1 2 3 2 1]))
            assert(isequaln(q.YData,[1 1 4 NaN 2 -2]) && isnan(q.XData(4)))
            assert(isequal([h.YData j.YData a.YData b.YData],[2 4 4 2]))
            assert(isequal([h.XData j.XData a.XData b.XData],[-2 -2 1 1]))
        case 8  % 根式分母两侧的高度
            assert(nnz(isnan(p.YData))==1 && all(x~=0))
            assert(max(abs(f(u)-(sqrt(4+5*u)+2)/5))<1e-13)
        case 9  % 标出纵轴两旁的读数
            assert(nnz(isnan(p.YData))==1 && all(x~=0))
            assert(all(round(f(u),2)==0.45) && f(u(1))>f(u(2)))
        case 10  % 余弦曲线与平方界
            assert(isequal(p(1).YData,-b) && isequal(p(2).YData,b))
            assert(isequal(p(3).YData,y) && all(abs(y)<=b))
            assert(max(abs(y(k)-[-1/18 2/9]))<1e-13)
        case 11  % 倒数等距的振荡取点
            assert(isequaln(p(3).YData,y) && nnz(isnan(y))==1)
            ok = ~isnan(x);
            assert(min(abs(x(ok)))==0.04 && all(abs(y(ok))<=abs(x(ok)).*sqrt(4+x(ok))))
            assert(isequal(p(1).YData,-b) && isequal(p(2).YData,b))
        case 12  % 方向开关的三个取值
            assert(isequal(s,[1 0 -1]) && isequal(p.YData,[1 -1]))
            assert(q.XData==2 && q.YData==0)
        case 13  % 沿半周期判号
            assert(isequal(s,[1 -1 1 -1]) && sin(pi)>0)
            assert(isequal(p.XData,-1:0.5:1) && all(p.YData==0))
        case 14  % 分两支画商
            assert(isnan(y(2)) && max(abs(y([1 3])-[-2.99 3.01]))<1e-12)
            assert(isequal(p.YData,[-3 3]) && all(p.XData==1))
        case 15  % 二次曲线的端点归属
            assert(isequal(k,[true true false]) && max(abs(y-[3.21 3 1.21]))<1e-12)
            assert(p.YData==1 && q.YData==y(2))
        case 16  % 两个分界的空实点
            assert(isequal(p.YData(:),[2;1]) && isequal(q.YData(:),[-2;-1]))
            assert(isequal(p.XData(:),[-1;2]) && isequal(q.XData(:),[-1;2]))
        case 17  % 取整后的余弦
            assert(isequaln(trace.YData,[1 1 NaN 2 2 NaN 2 2 NaN 1 1]))
            assert(isequal(hole.XData,[0.75 1 1.25]))
            assert(isequal(hole.YData,[1 2 1]))
            assert(isequal(dot.XData,0.5:0.25:1.5) && isequal(dot.YData,[1 2 3 2 1]))
        case 18  % 两圆与过交点的直线
            assert(abs(X-1.44)<1e-13 && abs(Y-1.92)<1e-13 && abs(s-7.2)<1e-13)
            assert(abs((X-2)^2+Y^2-4)<1e-13 && abs(X^2+Y^2-r^2)<1e-13)
            assert(abs(Y-r*(1-X/s))<1e-13 && isequal(ax.DataAspectRatio,[1 1 1]))
            assert(max(abs(hypot(blue.XData-2,blue.YData)-2))<1e-13)
            assert(max(abs(hypot(red.XData,red.YData)-r))<1e-13)
            assert(isequal(linePQ.XData,[0 s]) && isequal(linePQ.YData,[r 0]))
    end
end
