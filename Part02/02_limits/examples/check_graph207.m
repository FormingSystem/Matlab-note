function logText = check_graph207(folder)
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
    source = fileread(fullfile(here,'graph207.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==35)
    logText = sprintf('第二篇 2.7　导数及变化率\nMATLAB R%s，graph207.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,34);
    for n = 1:34
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        checkValues207(strjoin(lines(2:end),newline),n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:34,''),strjoin(outputs,newline)))
    fprintf('GRAPH207_OK sections=34\n')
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
            file = fullfile(folder,sprintf('graph207_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        '2 5 5 5 3 10 10 9'
        '-1 -2.0 -3.8 -4.0 0 0.0 0.0 0.0 1 6.0 4.2 4.0'
        '2 3.00000 2.66667 3 2.00000 2.00000 4 1.50000 1.33333'
        '0.0000 0.0 60.0 1.7496 15.0 45.0 3.4993 60.0 0.0'
        '3 -4 -5 -1 4 -3 -3 -3 5 0 -1 -5'
        '2 222 4 114 160 168'
        '1 1.71828 0.4 1.22956 0.05 1.02542'
        '-1 3 2.125 2 0 0 0 -0 1 -1 -1.875 -2'
        '-1 -1 -0.0625 0 0 0 1 1 0.0625'
        '0 2 2 3 1 2 2 2'
        '0 1 2.000000 2 3 0.666667'
        '0 -0 2 1 5 2.5 6 3 2'
        '0 1 2 5 3 5 5 1 7 1 8 4'
        '0 2 2 2 3 0 3 5 -2 5 7 0 7 8 3'
        '0 0 0 2 4 1 4 8 4 6 12 9 8 16 16'
        '-2 9 -1 0 0 -3 1.5 3.75'
        '0 8 2 5 4 4 6 5 8 8 10 13 3 2 9 8'
        '1 5 4 3 2 1 1 1 3 -1 -2 -3'
        '-0.5 1.625 0.5 1.125 0 1 1 0 0.5 1.375 1.5 -0.125 1 2 2 0 1.5 2.125 2.5 -0.375'
        '0.5 2.4 -0.6 1 3 0.0 2 2.4 -0.6'
        '-1 5 5 6 0 3 5 3'
        '0 80 -6 10 50 -1.5'
        '2 50 55.55556 4 40 40.00000 6 30 32.80000'
        '0 1 4 1 3 0 2 1 -4'
        '-1 2 2.00 1.99 1 2 -1.99 -1.99 3 2 1.99 2.00'
        '-3.99 2.98005 -2.00 1.00000 0.00 3.00000 1.00 5.50000 3.99 912.95005'
        '-1.01 1 -1.00 3 1.00 1'
        '0 260 10 200 20 160 30 130 40 110'
        '4 68 8 92 16 92 20 68'
        '1 8 3 40'
        '1 1 0.9999000 0.9999000'
        '0.04 1 0.9411765 0.9411765'
        '0.004 1 0.1379310 0.1379310'
        '0.5 1 1.75 1 1.5 4.75 0.5 1.5 3.25'
    };
    assert(strcmp(regexprep(out,'\s+',' '),expected{n}))
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end

function checkValues207(source207,section207)
    entry207 = findall(groot,'Type','figure');
    old207 = get(groot,'DefaultFigureVisible');
    restore207 = onCleanup(@() finish(entry207,old207));
    set(groot,'DefaultFigureVisible','off')
    % 先声明将按下标或冒号读取的变量，避免将名称解析为函数。
    x = []; b = []; m = []; z = [];
    evalc(source207);
    switch section207
        case 1  % 固定切点与移动的交点
            assert(p.YData(281)==5 && q.YData(381)==10 && r.YData(381)==9)
        case 2  % 在切点周围放大
            assert(p.YData(201)==6 && abs(q.YData(201)-4.2)<1e-12 && s.YData(1)==-4)
        case 3  % 在双曲线上画切线
            assert(p.YData(251)==2 && q.YData(251)==2 && abs(q.YData(351)-4/3)<1e-12)
        case 4  % 同一次下落的两个方向
            assert(abs(p.YData(151)-15)<1e-11 && abs(q.YData(301))<1e-11)
        case 5  % 过同一点的两个方向
            assert(p.YData(451)==-3 && q.YData(451)==r.YData(451) && r.YData(551)==-5)
        case 6  % 穿过两侧读数的直线
            assert(isequal(q.XData,[2 4]) && p.YData(3)==160 && mean(q.YData)==168)
        case 7  % 以相同倍数放大两轴
            assert(numel(p)==3 && p(1).XData(end)==1 && all(diff(b)<0) && all(b>1) && p(3).YData(201)==0)
        case 8  % 放大抛物线与切线
            assert(isequal(p.YData(k),[3 0 -1]) && isequal(q.YData(k)-l.YData(k),[1/8 0 1/8]))
        case 9  % 穿过切点的曲线
            assert(isequal(q.YData(k)-l.YData(k),[-1/16 0 1/16]) && p.YData(end)==2)
        case 10  % 等高两点的两条切线
            assert(isequal(p.YData(k),[2 2]) && isequal(b.YData(k),[2 2]) && isequal(c.YData(k),[3 2]))
        case 11  % 根式曲线上的两条切线
            assert(isequal(p.YData(k),[1 3]) && s==2 && abs(w-2/3)<1e-14 && p.YData(1)==0)
        case 12  % 四条割线和一条切线
            assert(p.YData(401)==3 && isequal(m(:).',[0 1 2.5 3]) && diff(l.YData)==2*diff(l.XData))
        case 13  % 沿标尺运动的位置记录
            assert(isequal(diff(p.YData)./diff(p.XData),[2 0 -2 0 3]))
        case 14  % 各段内部的速度
            assert(numel(p)==5 && isequal(z(:).',[2 0 -2 0 3]) && isequal(p(3).XData,[3 5]))
        case 15  % 两台车从同一点出发
            assert(isequal(p.YData(k)-q.YData(k),[0 3 4 3 0]) && all(p.YData>=q.YData))
        case 16  % 沿曲线比较四条切线
            assert(isequal(p.YData(ismember(x,a)),[2 6 4 2.875]) && max(abs(b(:).'-[9 0 -3 3.75]))<1e-12)
        case 17  % 曲线上的区间和切点
            assert(isequal(p.YData(b),[8 5 4 5 8 13]) && diff(q.YData)==diff(q.XData))
        case 18  % 同一点的同一条切线
            assert(isequal(p.YData(k),[5 1 -1]) && isequal(r.YData(k),[4 1 -2]) && isequal(q.YData(k),[3 1 -3]))
        case 19  % 同一条直线与三次曲线
            assert(isequal(v,[1.125 0 -.125 0 -.375]) && isequal(q.YData(k),[.5 1 1.5 2 2.5]))
        case 20  % 水平切线与等高点
            assert(isequal(p.YData(k),[2.4 3 2.4]) && all(q.YData==3) && max(p.YData)==3)
        case 21  % 两条直线各切在哪里
            assert(isequal(p.YData(k),[5 3]) && isequal(q.YData(k),[5 5]) && isequal(r.YData(k),[6 3]))
        case 22  % 同一散热片的两段切线
            assert(isequal(p.YData(k),[80 50]) && isequal(m,[-6 -1.5]) && p.YData(end)==35)
        case 23  % 发热元件断电后的温度
            assert(isequal(p.XData(k),q.XData) && isequal(q.YData,[50 40 30]) && max(abs(p.YData(k)-[500/9 40 32.8]))<1e-12)
        case 24  % 同一高度的两条切线
            assert(isequal(p.YData(51+100*a),[1 3 1]) && all(m==4-4*a))
        case 25  % 接头左右的两格斜率
            assert(all(p.YData(k)==2) && max(abs(s(k)-[1.99 -1.99 2]))<1e-10 && max(abs(s(k-1)-[2 -1.99 1.99]))<1e-10)
        case 26  % 只改右侧的一段
            assert(isequal(p.YData(k(2:4)),[1 3 5.5]) && p.YData(end)>900 && min(p.XData)>-4 && max(p.XData)<4)
        case 27  % 分开绘制跳跃的两支
            assert(p.XData(end)<-1 && p.YData(end)==1 && isequal(q.XData(k),[-1 1]) && isequal(q.YData(k),[3 1]))
        case 28  % 温度与输出电压
            assert(isequal(p.YData,[260 200 160 130 110]) && diff(p.YData([2 4]))/diff(p.XData([2 4]))==-3.5)
        case 29  % 两组频率下的幅值
            assert(isequal(p.XData,[4 8 16 20]) && isequal(p.YData,[68 92 92 68]))
        case 30  % 从虚线上回读两点
            assert(isequal(p.YData(k),[8 40]) && p.YData(3)==24 && diff(p.YData(k))/diff(p.XData(k))==16)
        case 31  % 原点附近的第一幅
            assert(isequal(p.XData(k),[0 1]) && p.YData(k(1))==0 && abs(p.YData(end)-(100*w)^2/(1+(100*w)^2))<1e-12)
        case 32  % 原点附近的第二幅
            assert(isequal(p.XData(k),[0 1]) && p.YData(k(1))==0 && abs(p.YData(end)-(100*w)^2/(1+(100*w)^2))<1e-12)
        case 33  % 原点附近的第三幅
            assert(isequal(p.XData(k),[0 1]) && p.YData(k(1))==0 && abs(p.YData(end)-(100*w)^2/(1+(100*w)^2))<1e-12)
        case 34  % 左右两段和跨段的割线
            assert(isequal(s,[1.75 4.75 3.25]) && isequal(g.YData,[0.125 3.375]) && isequal(p.XData(k),[.5 1 1.5]))
    end
end
