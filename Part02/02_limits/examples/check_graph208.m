function logText = check_graph208(folder)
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
    source = fileread(fullfile(here,'graph208.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==60)
    logText = sprintf('第二篇 2.8　导函数\nMATLAB R%s，graph208.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,59);
    for n = 1:59
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        checkValues208(strjoin(lines(2:end),newline),n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:59,''),strjoin(outputs,newline)))
    fprintf('GRAPH208_OK sections=59\n')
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
            file = fullfile(folder,sprintf('graph208_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        '0 1 1 2.5 2 3 3 2.5 4 1'
        '0 2 1 1 2 0 3 -1 4 -2'
        '-1 4 0 1 0 0'
        '1.0001 50 1.0625 2 2 0.5'
        '-1 -1 1 -1 1 1 3 1'
        '0.5 0.25 0.025 0.5'
        '-1 4 0 -6 0 2 -3 0 1 0 0 6'
        '-2 1.0000 -1 2.5000 0 3.0000 1 2.5000 2 1.0000'
        '-2 0.0000 -1 2.0000 0 1.0000 1 0.0000 2 2.0000'
        '-1 3.5 0.5 -3.0 0 4.0 1.0 -4.0 1 4.5 0.5 -3.0'
        '-2 0.8000 -1 2.0000 0 4.0000 1 2.0000 2 0.8000'
        '-1 0.0000 -0.5 0.5625 0 1.0000 0.5 0.5625 1 0.0000'
        '-2 -0.8000 -1 -1.0000 0 0.0000 1 1.0000 2 0.8000'
        '-3 0.0000 -2 2.2361 0 3.0000 2 2.2361 3 0.0000'
        '-2 0.0000 -1 1.7500 0 2.0000 1 2.2500 2 4.0000'
        '-1 2.0000 0 1.0000 1 2.0000 2 1.0000 3 0.0000'
        '-3 1.0000 -2 3.0000 -1 3.0000 1 -1.0000 2 -1.0000 3 2.0000'
        '0 3.0000 0.875 2.5000 1 2.0000 1.125 1.5000 2 1.0000'
        '0 15.0000 1 27.0000 2 45.0000 4 63.0000 6 69.0000'
        '0 20.0000 10 60.0000 20 80.0000 30 90.0000 40 95.0000'
        '1 2.0000 2 1.2500 3 1.0000 4 1.2500 5 2.0000'
        '0 19.0000 4 16.0000 10 22.0000 16 28.0000 22 22.0000 24 19.0000'
        '-1 -2.00000 -3.75000 0 0.00000 0.00000 1 6.00000 4.25000'
        '-1 -0.50000 -1.32031 0 0.00000 0.00000 1 3.50000 1.69531'
        '0 -0.500000 3 -0.250000 8 -0.166667'
        '-2 -4 0 2 4 0'
        '0 0 -4 1 -3 0 1.5 -0.9375 9.5'
        '0 0 2 8 4 14 6 18 8 20'
        '0 4.0 2 3.5 4 2.5 6 1.5 8 1.0'
        '0 3.00 3 2.50 6 1.50 9 0.75 12 0.50 15 0.50'
        '0 -4.0000 5 -2.6667 15 -1.6667 20 -0.6000 40 -0.5000'
        '1 -1 1 2'
        '-1 2 3'
        '0.999 0.233444 1.000 0.333333 1.001 0.433222'
        '-1 0 2'
        '-1 -1.25000 -0.78590 0 0.00000 0.00000 1 0.66421 0.72214'
        '-1 0.75000 1.75000 0 0.00000 0.00000 1 1.25000 2.25000'
        '-1 0.73100 -0.10994 0.52002 0 0.00000 0.00000 0.00000 1 0.52002 -0.10994 0.73100'
        '-1 1.04124 -0.02632 0.95789 0 0.00000 0.00000 0.00000 1 0.95789 -0.02632 1.04124'
        '-1 0 1.66667 0 -1 1 1 0 0.333333'
        '0 1 0 0.5 1.20833 0.75 1 1.66667 1'
        '-1 -2 1 2 0 -2 2 -0 1 -2 1 -2'
        '-1 -3 2 3 0 0 0 1 3 -1.5 1 3 0 3 0'
        '1 2 -2 4 2 0 -2 5 3 -2 -2 4'
        '1 2.83333 1 -1 -0.5 2 2 1 0 -1 3 1.16667 1 1 -0.5'
        '0 -1 -2 2 1 -2 0 2 2 -1 2 2'
        '-1 2.66667 0 -2 0 2 -1 0 1 1.33333 0 2'
        '0 0 0 4 -6 1 1 1 -2 -6 2 0 -4 -8 -6'
        '1 0 2 4.5 3 6 4 7.5 5 12'
        '2 2.5 -3 3 1 0 4 2.5 3'
        '-1.125 0.25 -1 0 -0.875 0.25'
        '-1 -2 2'
        '-1 3 -0.5 4 0 5'
        '-2 -1 2 -1 0 0 0 1 2'
        '5 0 -1'
        '0 3 1 1'
        '0 20 8 2 32 4 4 36 0 6 36 0'
        '0 0 2 4 3 4 5 12 7 14'
        '0 2 2 2 3 0 3 5 4 5 7 1'
    };
    assert(strcmp(regexprep(out,'\s+',' '),expected{n}))
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end

function checkValues208(source208,section208)
    entry208 = findall(groot,'Type','figure');
    old208 = get(groot,'DefaultFigureVisible');
    restore208 = onCleanup(@() finish(entry208,old208));
    set(groot,'DefaultFigureVisible','off')
    % 先声明将按下标或冒号读取的变量，避免将名称解析为函数。
    x = []; m = [];
    evalc(source208);
    switch section208
        case 1  % 从五处切线读取斜率
            assert(isequal(p.YData,[1 2.5 3 2.5 1]) && isequal(m,2-a))
        case 2  % 把斜率描在同一横坐标处
            assert(isequal(p.XData,0:4) && isequal(p.YData,2-a))
        case 3  % 三次曲线与导函数
            assert(isequal(p.YData([101 301]),[4 0]) && all(q.YData([101 301])==0))
        case 4  % 根式的起点
            assert(p.XData(1)==1 && all(q.XData>1) && q.YData(1)==50)
        case 5  % 在尖角两边分别画导函数
            assert(p.XData(end)==q.XData(1) && p.YData(end)==-1 && q.YData(1)==1)
        case 6  % 逐级放大后仍留下的折角
            assert(abs(q.YData(151)-.025)<1e-12 && s.YData(151)==.5)
        case 7  % 原函数和前两阶导函数
            assert(isequal(s.YData(k),[-6 0 6]) && isequal(q.YData(k),[0 -3 0]))
        case 8  % 等间隔的五个读图点
            assert(isequal(p.YData(k),[1 2.5 3 2.5 1]))
        case 9  % 两个转弯处和中间的斜坡
            assert(isequal(p.YData(k),[0 2 1 0 2]))
        case 10  % 三条曲线配三种斜率描述
            assert(isequal(p.YData(k),[3.5 4 4.5]) && q.YData(201)==1 && r.YData(201)==-4)
        case 11  % 山峰两侧的坡度
            assert(isequal(p.YData(k),[0.8 2 4 2 0.8]))
        case 12  % 双谷之间的小峰
            assert(isequal(p.YData(k),[0 9/16 1 9/16 0]))
        case 13  % 经过原点的两段弯道
            assert(isequal(p.YData(k),[-0.8 -1 0 1 0.8]))
        case 14  % 圆弧两端的走向
            assert(p.YData(1)==0 && p.YData(end)==0 && p.YData(301)==3)
        case 15  % 中央变平的一段曲线
            assert(isequal(p.YData(k),[0 1.75 2 2.25 4]))
        case 16  % 弧线接上斜直线
            assert(isequal(p.YData(k),[2 1 2 1 0]) && p.YData(x==1.01)==3-1.01)
        case 17  % 有两段平台的折线
            assert(isequal(diff(p.YData)./diff(p.XData),[2 0 -2 0 3]))
        case 18  % 中央急降的曲线
            assert(isequal(p.YData(k),[3 2.5 2 1.5 1]))
        case 19  % 薄膜厚度随时间的变化
            assert(isequal(p.YData(k),[15 27 45 63 69]))
        case 20  % 充电时的容量读数
            assert(isequal(p.YData(k),[20 60 80 90 95]))
        case 21  % 转速与单件耗能
            assert(isequal(p.YData(k),[2 1.25 1 1.25 2]))
        case 22  % 一天内的模拟气温
            assert(max(abs(p.YData(k)-[19 16 22 28 22 19]))<1e-12)
        case 23  % 在抛物线的同一点放大
            assert(isequal(p.YData(k),[-2 0 6]) && isequal(q.YData(k),[-3.75 0 4.25]))
        case 24  % 在三次曲线的同一点放大
            assert(isequal(p.YData(k),[-0.5 0 3.5]) && isequal(q.YData(k),[-169/128 0 217/128]))
        case 25  % 翻转后沿横坐标比斜率
            assert(p.XData(1)==-1 && p.YData(1)==3 && all(q.XData>-1) && isequal(q.XData(k),[0 3 8]) && isequal(q.YData(k),[-1/2 -1/4 -1/6]))
        case 26  % 给两条线各留一个断口
            assert(isnan(p.YData(501)) && isnan(q.YData(501)) && isequal(p.YData(k),[-4 4]) && isequal(q.YData(k),[0 0]))
        case 27  % 两个零分别属于哪一条线
            assert(isequal(p.YData(k),[0 -3 -0.9375]) && isequal(q.YData(k),[-4 0 9.5]))
        case 28  % 模拟记录中的累计电荷
            assert(isequal(p.XData,0:2:8) && isequal(diff(p.YData),[8 6 4 2]))
        case 29  % 从五笔电荷估计五处电流
            assert(isequal(p.XData,0:2:8) && isequal(p.YData,[4 3.5 2.5 1.5 1]))
        case 30  % 把区间温差配回采样时刻
            assert(isequal(p.XData,0:3:15) && isequal(p.YData,[3 2.5 1.5 0.75 0.5 0.5]))
        case 31  % 非等距温度下的灵敏度
            assert(isequal(p.XData,[0 5 15 20 40]) && isequal(p.YData,[-4 -8/3 -5/3 -3/5 -1/2]))
        case 32  % 两段线在同一横坐标处怎样接续
            assert(isequal(p.YData,[0 2 -1]) && isequal(q.YData,[2 3]) && u.YData==-1 && v.YData==2)
        case 33  % 改动一处高度后的折线
            assert(isnan(p.YData(201)) && p.YData(401)==0 && q.YData==2 && r.YData==3)
        case 34  % 在竖直方向检查曲线
            assert(isnan(p.YData(2001)) && isreal(p.YData) && p.YData(5001)==q.YData && q.XData==1)
        case 35  % 常值段与两条变化曲线
            assert(p.YData(end)==-1 && q.YData(1)==0 && r.YData==2 && p.YData(2)==2)
        case 36  % 放大横坐标 1 附近的曲线
            assert(p.YData(401)==0 && q.YData(401)==0 && abs(q.YData(801)-(0.25+4*(sqrt(1.25)-1)))<1e-12)
        case 37  % 放大横坐标 0 附近的曲线
            assert(p.YData(401)==0 && q.YData(401)==0 && isequal(q.YData(k),[1.75 0 2.25]))
        case 38  % 以半径 1 比较三个中心
            assert(isequal(p.YData,fliplr(s.YData)) && q.YData(401)==0 && q.YData(1)<0 && p.YData(1)>s.YData(1))
        case 39  % 以半径 1/4 比较三个中心
            assert(isequal(p.YData,fliplr(s.YData)) && q.YData(401)==0 && q.YData(1)<0 && p.YData(1)>s.YData(1))
        case 40  % 比较两处的斜率
            assert(isequal(p.YData(k),[0 -1 0]) && abs(q.YData(101)-5/3)<1e-12)
        case 41  % 比较两条曲线的变化
            assert(isequal(q.YData(k),[0 0.75 1]) && abs(p.YData(151)-29/24)<1e-12)
        case 42  % 三条曲线的对应关系
            assert(isequal(p.YData(k),[-2 -2 -2]) && isequal(q.YData(k),[1 2 1]) && isequal(r.YData(k),[2 0 -2]))
        case 43  % 四条曲线的求导次序
            assert(isequal(p.YData(k),[-3 0 3]) && isequal(q.YData(k),[2 1 0]) && all(r.YData==3) && isequal(u.YData(k),[0 -1.5 0]))
        case 44  % 滑台的三组读数
            assert(isequal(p.YData(k),[2 0 -2]) && all(q.YData==-2) && isequal(r.YData(k),[4 5 4]))
        case 45  % 滑台的四组读数
            assert(abs(p.YData(101)-17/6)<1e-12 && all(q.YData==1) && isequal(r.YData(k),[-1 0 1]) && isequal(u.YData(k),[-.5 -1 -.5]))
        case 46  % 二次函数的两次求导
            assert(isequal(p.YData(k),[-1 -2 -1]) && isequal(q.YData(k),[-2 0 2]) && all(r.YData==2))
        case 47  % 比较函数值和斜率的变化
            assert(p.YData(201)==2 && isequal(q.YData(k),[0 -1 0]) && isequal(r.YData(k),[-2 0 2]))
        case 48  % 从原函数到三阶导数
            assert(isequal(p.YData(k),[0 1 0]) && isequal(q.YData(k),[0 1 -4]) && isequal(r.YData(k),[4 -2 -8]) && all(u.YData==-6))
        case 49  % 小车沿标尺运动
            assert(isequal(p.XData(k),1:5) && isequal(p.YData(k),[0 4.5 6 7.5 12]))
        case 50  % 与连续运动模型对照
            assert(isequal(p.YData(k),[2.5 1 2.5]) && isequal(q.YData(k),[-3 0 3]))
        case 51  % 尖点两侧的割线
            assert(isequal(p.XData(k),[-1.125 -1 -0.875]) && isequal(p.YData(k),[.25 0 .25]) && all(r.XData==-1) && q.YData(2)==0)
        case 52  % 折点两侧的导函数
            assert(p.YData(301)==-1 && isequaln(q.YData,[-2 -2 NaN 2 2]))
        case 53  % 半单位一级的量化输出
            assert(isequal(q.YData,k+5) && all(isnan(p.YData(3:3:end))) && all(r.YData(1:3:end)==0))
        case 54  % 有绝对值的乘积
            assert(isequal(p.YData(k),[-1 0 1]) && isequal(q.YData(k),[2 0 2]))
        case 55  % 直线和折线相减
            assert(isequal(p.YData([1 101 201]),[-5 0 -1]) && isequaln(q.YData,[5 5 NaN -1 -1]))
        case 56  % 跳变与平滑相接
            assert(p.YData(end)==0 && isequal(q.YData,[3 1]) && r.YData(1)==1 && r.YData(end)==.25)
        case 57  % 加热后转入恒温
            assert(isequal(p.YData(k),[20 32 36 36]) && isequal(q.YData(k),[8 4 0 0]))
        case 58  % 传送带累计行程
            assert(isequal(p.XData,[0 2 3 5 7]) && isequal(p.YData,[0 4 4 12 14]))
        case 59  % 各段速率及其端点
            assert(isequal(reshape(p.YData(1:3:end),1,[]),[2 0 4 1]) && all(isnan(p.XData(3:3:end))))
    end
end
