function logText = check_graph202(folder)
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
    source = fileread(fullfile(here,'graph202.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==30)
    logText = sprintf('第二篇 2.2　函数的极限\nMATLAB R%s，graph202.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,29);
    for n = 1:29
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        checkValues202(strjoin(lines(2:end),newline),n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:29,''),strjoin(outputs,newline)))
    fprintf('GRAPH202_OK sections=29\n')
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
            file = fullfile(folder,sprintf('graph202_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        'NaN 0.25 0.5'
        '2 0.207107 0.25 1e-07 0 0.331519'
        '0 3.3 2 1'
        '0.500 0.400 0.250 0.222 0.167 0.154 0.125 0.118'
        '1.9 -29 2.1 31'
        '1.57080 -6.90776'
        '2 4 1 2'
        '2.0001 4.0000 4.9999'
        '2 3.000000 4.000000 8 3.000000 4.000000 16 3.000000 4.000000'
        '3 2 1 3 3'
        '2 20000.33 20000.33 5 100.22 -99.78'
        '1 -10000.00 -10000.00 3 9999.25 9999.25 5 -99.81 100.19'
        '3.99 1.01 4.00 3.00 4.01 2.99'
        '2 2 5 2'
        '2 2 4 4'
        '0.1 0.997502 5.002498 0.01 0.999975 5.000025 0.001 1.000000 5.000000'
        '0.1 1.000136 3.999864 0.001 1.000000 4.000000 NaN 4'
        '1.10 3.00 4.95'
        '1 4 4 5 4 1 3 2'
        '5 3 4 1'
        '1 4 2 2 4 5 3 1'
        '1.999 2.001 0.5001250 0.4998750'
        '-2.01 125.688 -1.99 -124.313 1.99 -124.313 2.01 125.688'
        '1.9 -0.8764 2.1 0.7930'
        '1 -3.9999867 0.1 -3.9999999'
        '7.390534 7.389056 7.387579'
        '1.99 2.71036 2.01 2.85815 1 4.38331 5.86358 10 -15.63679 -15.63679'
        '0.5 2.66667 4.45926 0 1e-07 -0.00000 5.26143 76'
        '-2.6181 -2.6170 -0.5240 -0.5230 0.5230 0.5240 2.6170 2.6181'
    };
    assert(strcmp(regexprep(out,'\s+',' '),expected{n}))
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end

function checkValues202(source202,section202)
    entry202 = findall(groot,'Type','figure');
    old202 = get(groot,'DefaultFigureVisible');
    restore202 = onCleanup(@() finish(entry202,old202));
    set(groot,'DefaultFigureVisible','off')
    % 预先声明供下标 end 使用的名字，避免被解析成同名函数。
    a = 0; u = 0;
    evalc(source202);
    switch section202
        case 1  % 同一段曲线的三个版本
            assert(nnz(isnan(y))==1 && isequaln(values,[NaN 0.25 0.5]) && all(abs(y(isfinite(y))-1./(x(isfinite(y))+2))<1e-12))
        case 2  % 放大根式商的图像
            assert(any(y==0) && max(y)>0.3 && nnz(isnan(y))==1)
        case 3  % 实点和空圈分别记录什么
            assert(nnz(isnan(u))==2 && all(u([4 5 7 8])==3.3))
        case 4  % 观察有限个周期
            assert(min(x)>0 && all(q>=min(x) & p<=max(x)) && max(abs(f(q)-1))<1e-12)
        case 5  % 两支曲线要分开画
            assert(isnan(y(401)) && y(400)<-12 && y(402)>12)
        case 6  % 正切和对数的不同边界
            assert(nnz(diff(isnan(y)))==4 && all(t>0) && log(t(1))<-6)
        case 7  % 沿线段读两个指定位置
            assert(isequal(y,[1 2]))
        case 8  % 从两侧靠近同一竖线
            assert(u(3)==2 && v(3)==5 && u(2.99)>2 && v(3.01)<5)
        case 9  % 在三个位置分别读左右两侧
            assert(all(u>5 & v>5) && max(abs(f(u)-3))<1e-10 && max(abs(f(v)-4))<1e-10)
        case 10  % 从图上按条件找位置
            assert(isequal(x(known & ~agreeLR),3) && isequal(x(~known & agreeLR),2))
            assert(isequal(x(~agreeLR),[1 3]) && isequal(x(known & R==value & L~=value),3))
        case 11  % 在两处分别追踪曲线的去向
            assert(all(f([1.99 2.01])>1e4) && f(4.99)>100 && f(5.01)<-99)
        case 12  % 逐段追踪四支曲线
            assert(all(f([0.99 1.01])<-9e3) && all(f([2.99 3.01])>9e3))
            assert(f(4.99)<-99 && f(5.01)>100)
        case 13  % 周期复位的给定电压
            assert(max(abs(u-[1.01 3 2.99]))<1e-12)
        case 14  % 在两个接缝处检查各段的高度
            assert(isequal([a(end) b c(1)],[2 2 5 2]) && all(w-3>0))
        case 15  % 用实立方根画出左段
            assert(isreal(a) && isequal([a(end) v c(1)],[2 2 4 4]))
        case 16  % 根式在零点左右的两支
            assert(all(abs(f(h)+f(-h)-6)<1e-12) && f(-1)<1 && f(1)>5)
        case 17  % 分别计算零点两侧的指数商
            assert(isnan(f(0.001)) && f(-0.001)==1 && g(0.001)==4)
            assert(max(abs(g(r)+f(-r)-5))<1e-10)
        case 18  % 给一个横坐标安排三种高度
            assert(isequal([left(2) mid right(2)],[1 3 5]))
        case 19  % 用一条斜线满足三个方向的要求
            assert(isequal([L;R;value],[4 1;4 3;5 2]))
        case 20  % 从右极限确定斜线的起点
            assert(isequal(g(a),[5 3]) && all(g(a)~=value))
        case 21  % 按规定分配两条边界
            assert(isequal([L;R;value],[4 5;2 3;2 1]))
        case 22  % 对数差商在横坐标 2 处的空点
            assert(all(p.XData<2) && all(q.XData>2))
            assert(all(p.YData>0.5) && all(q.YData<0.5))
            assert(r.XData==2 && r.YData==0.5 && isequal(r.MarkerFaceColor,[1 1 1]))
        case 23  % 把两条渐近线之间的一段单独画出
            assert(numel(p)==3 && all(p(1).XData < -2) && all(abs(p(2).XData)<2) && all(p(3).XData>2))
            assert(isequal(sign(f(z)),[1 -1 -1 1]) && all(abs(f(z))>120))
        case 24  % 把立方分母的两支分开画
            assert(numel(p)==2 && all(p(1).YData<0) && all(p(2).YData>0))
            assert(f(1.9)<-0.8 && f(2.1)>0.7)
        case 25  % 在两个横轴范围内读余弦差与平方之商
            assert(numel(panels)==2 && min(x)>0 && all(abs(f(x)-f(-x))<1e-10))
            assert(abs(f(x(1))+4)<1e-6)
        case 26  % 比较两侧的幂值和参照高度
            assert(all(p(1).YData>exp(2)) && all(p(2).YData<exp(2)))
        case 27  % 用横向距离重画对数项
            assert(~any(u>=2) && ~any(v<=2) && all(2-h<2) && all(2+h>2))
            assert(f(u(end))>2 && f(v(1))>2 && all(f(2+[-1 1]*1e-10)<-15))
        case 28  % 对照正常取点和极小取点
            assert(numel(panels)==2 && all(x~=0) && any(y==0) && any(y>2.5))
        case 29  % 按正切的相邻分支断开曲线
            assert(numel(cut)==4 && nnz(isnan(y))==8)
            assert(all(abs(x(cut)-pi*[-5 -1 1 5]/6)<0.002))
    end
end
