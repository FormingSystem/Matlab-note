function logText = check_graph205(folder)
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
    source = fileread(fullfile(here,'graph205.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==32)
    logText = sprintf('第二篇 2.5　连续性\nMATLAB R%s，graph205.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,31);
    for n = 1:31
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        checkValues205(strjoin(lines(2:end),newline),n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:31,''),strjoin(outputs,newline)))
    fprintf('GRAPH205_OK sections=31\n')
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
            file = fullfile(folder,sprintf('graph205_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        '4 0 6'
        '1 2 2 1 3 2'
        '-1.25 -2 -1 -1 -0.75 -1'
        '-2 0 2 0'
        '0 0 1'
        '1 2 2 2 3 2'
        '1 2 2 5'
        '10 -11.900 15 2.225'
        '1 2 3 4 5 3 7 2 9 3'
        '2 5 6 3'
        '2 3 1 4 5 3'
        '4 2 6 2'
        '3 4 4 1'
        '2 1 3 5 3 5'
        '2 1 4 6 1 4'
        '3 1 5 4'
        '1 1 2 4 4 1 7 4 9 1 10 1'
        '2.5 -4 2.75 -8 3.25 8 3.5 4'
        '2.75 -8 3 3 3.25 8'
        '3 3 1'
        '2 0.75 2'
        '3 1 3'
        '2 6 3'
        '-2 0.707107 0 0.707107 2 0.707107'
        '0.429204 3.570796 3.570796'
        '1 2 3 3 3 5 5 5'
        '1 2 2 4 4 1 1 3'
        '1 2 2 2 3 4 1 4'
        '1 2 2 5 5 6'
        '1.2125 -0.00493555 1.2130 -0.00222940 1.2135 0.00047856'
        '1.0105000 -0.385849 1.0105001 -0.185861 1.0105002 0.014128'
    };
    assert(strcmp(regexprep(out,'\s+',' '),expected{n}))
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end

function checkValues205(source205,section205)
    entry205 = findall(groot,'Type','figure');
    old205 = get(groot,'DefaultFigureVisible');
    restore205 = onCleanup(@() finish(entry205,old205));
    set(groot,'DefaultFigureVisible','off')
    % 预先声明供下标 end 使用的名字，避免被解析成同名函数。
    x = 0; y = 0;
    evalc(source205);
    switch section205
        case 1  % 四笔样本会漏过改点
            assert(numel(p.XData)==4 && all(x~=2) && q.YData==6)
        case 2  % 从图上分别读三件事
            assert(nnz(isnan(p.XData))==3 && isequal(q.YData,[3 4]))
        case 3  % 向下取整的开闭端点
            assert(numel(findall(ax,Type="line"))==12 && isequal(p.XData,[1 2]))
        case 4  % 两个端点只看区间内侧
            assert(max(abs(x.^2+y.^2-4))<1e-12 && isequal(q.XData,[-2 2]))
        case 5  % 复合函数的两个区间
            assert(isnan(p.XData(2001)) && y(2000)<-100 && y(2002)>100)
        case 6  % 同一高度出现三次
            assert(all(q.YData==2) && f(.5)<2 && f(3.5)>2)
        case 7  % 传感器输出达到三伏
            assert(isequal(q.YData,[2 5]) && p.YData(1)==1)
        case 8  % 在交点附近放大
            assert(v(1)<0 && v(2)>0 && abs(e(1)+40)<1e-10)
        case 9  % 折线上的三处接缝
            assert(isequal(o.YData,[2 1 5]) && isequal(p.YData,[2 4 3 2 3]) && nnz(isnan(l.XData))==2)
        case 10  % 两支曲线和一条线段
            assert(isequal(p.YData,[5 3]) && isequal(o.YData,[2 2 4]) && y(201)==2 && y(803)==2 && nnz(isnan(x))==2)
        case 11  % 折点和另外给出的值
            assert(isequal(o.XData,p.XData) && isequal(p.YData,[1 3]) && l.YData(6)==1 && isnan(x(3)))
        case 12  % 曲线与折线的接点
            assert(y(403)==2 && p.YData(1)==3 && p.YData(2)==4 && nnz(isnan(y))==2 && isequal(o.XData,[4 6]))
        case 13  % 避开极点再改点
            assert(isnan(l.XData(552)) && y(401)==2 && o.YData==2 && isequal(p.YData,[4 1]))
        case 14  % 改值与改变一侧的高度
            assert(y(2)==1 && y(4)==3 && isnan(l.XData(3)) && isequal(o.YData,[1 3]) && isequal(p.YData,[3 5]))
        case 15  % 两端都取高值
            assert(nnz(isnan(y))==2 && isequal(p.XData,[2 6]) && isequal(p.YData,[4 4]) && isequal(o.YData,[1 1]))
        case 16  % 两边都不取时的点值
            assert(nnz(isnan(x))==2 && isequal(o.YData,[2 2 5]) && isequal(p.YData,[1 4]))
        case 17  % 两个高速采样时段
            assert(isequal(o.XData,p.XData(2:5)) && all(o.YData+p.YData(2:5)==5) && nnz(isnan(l.XData))==4)
        case 18  % 倒数的两支
            assert(isnan(l.XData(382)) && max(y(1:381))<0 && min(y(383:763))>0 && isequal(2./(u-3),[-4 -8 8 4]))
        case 19  % 两支之间另给点值
            assert(p.XData==3 && p.YData==3 && isnan(l.XData(382)) && isequal(v,[-8 3 8]))
        case 20  % 直线与指数曲线
            assert(y(2)==p.YData && y(4)==o.YData && p.YData-o.YData==2 && isnan(l.XData(3)))
        case 21  % 约分式与点值
            assert(x(151)==2 && l.YData(151)==o.YData && o.YData==0.75 && p.YData==2)
        case 22  % 两段在空圈处相接
            assert(y(101)==3 && y(103)==3 && o.YData==3 && p.YData==1 && isnan(l.XData(102)))
        case 23  % 分子分母同时为零
            assert(all(l.YData==x+4) && o.XData==p.XData && o.YData==6 && p.YData==3)
        case 24  % 在两个奇整数处断开
            assert(isequal(l.XData(isnan(l.YData)),[-1 1]) && max(abs(l.YData(m)-1/sqrt(2)))<1e-13 && all(l.YData(abs(abs(x)-1)<.021 & k)>7.2))
        case 25  % 同一横坐标上的两个极限
            assert(isequal(l.XData(isnan(l.YData)),2) && abs(diff(p.YData)-pi)<1e-13 && z==b(2) && max(abs(l.YData(x==1 | x==3)-[2-pi/4 2+pi/4]))<1e-13)
        case 26  % 在右侧取值的接点
            assert(isequal(l.YData(x==1),[2 3]) && isnan(l.YData(252)) && isequal(p.YData,[3 5]) && l.YData(x==3)==5)
        case 27  % 同一个横坐标上的两个高度
            assert(isequal(l.YData(x==1),[2 4]) && isequal(l.YData(x==4),[1 3]) && nnz(isnan(l.YData))==2 && isequal(p.YData,[2 1]))
        case 28  % 共同极限与另给的点值
            assert(isequal(l.YData(x==3),[4 4]) && nnz(isnan(l.YData))==1 && isequal(p.YData,[2 1]) && isequal(left,right))
        case 29  % 空圈之间的单独赋值
            assert(isnan(l.XData(3)) && isnan(l.YData(3)) && isequal(p.XData,[1 2 5]) && isequal(p.YData,[2 5 6]))
        case 30  % 三次式在舍入区间内的局部图
            assert(isequal(l.XData([1 401]),[-5 5]) && abs(l.YData(201)+2.229403)<1e-8 && y(1)<0 && y(401)>0)
        case 31  % 放大末位的分界线
            assert(max(abs(l.XData([81 131 181])-[0 .1 .2]))<1e-12 && all(l.YData([81 131])<0) && l.YData(181)>0 && abs(l.YData(81)+.38584948)<1e-6)
    end
end
