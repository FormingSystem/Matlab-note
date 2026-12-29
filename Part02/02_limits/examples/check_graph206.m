function logText = check_graph206(folder)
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
    source = fileread(fullfile(here,'graph206.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==42)
    logText = sprintf('第二篇 2.6　无穷远处的极限与水平渐近线\nMATLAB R%s，graph206.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,41);
    for n = 1:41
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        checkValues206(strjoin(lines(2:end),newline),n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:41,''),strjoin(outputs,newline)))
    fprintf('GRAPH206_OK sections=41\n')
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
            file = fullfile(folder,sprintf('graph206_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        '-2 1.20 2 1.20'
        '-12 -1.487655 12 1.487655'
        '-1 1.000 2 1.000 3 2.000 5 2.125'
        '1.5708 0.63662 7.8540 0.12732 14.1372 0.07074 20.4204 0.04897'
        '-1 0 0 -2 2 0'
        '2.645751 1.50'
        '1 5 3 5 2 1'
        '-4 3 0 2 4 -3'
        '-2 2 2 4'
        '0.00 3 1.99 202 2.01 -198'
        '-3.1 2 101.804 -2.9 2 101.796 1.9 2 -7.958 2.1 4 14.038'
        '-9 -9.5 -0.5 0 -5 -5 2 7 5 11 11.5 0.5'
        '-9.0 9.625 -3.1 28.510 -2.9 -21.676 2.9 21.676 3.1 -28.510 9.0 -9.625'
        '4 3 2 1 4 5'
        '0 0.00000 1 0.33333 2 0.44444 3 0.33333'
        '1000 7.37431 -0.5688 4000 7.38536 0.5364 8000 7.38721 0.7209 16000 7.38813 0.8133'
        '0.4 2.68885 0.6 -2.19393 1 0.00000 5 1.73718'
        '0.001 3.28653 0.01 3.40459 0.8 10.62951 1.2 -9.60599 4 -0.84270 9 -0.61024'
        '-20 -2.94599 -10 -2.88276 -5 -2.71989 0 3.60555'
        '0 0.92621 5 3.81886 20 3.96038 40 3.98071'
        '-10 4.00000 -3 11.00000 -1 -5.00000 6 2.00000'
        '-4 3.00000 -1 -2.00000 0 -1.00000 1 -2.00000 4 3.00000'
        '-3 1.40000 -2 NaN -1 0.33333 1 -5.00000 2 NaN 3 11.00000'
        '-2 -2.60000 0 7.00000 2 -2.60000'
        '-10 -10.37500 -3 -4.60000 0 -1.00000 3 6.20000 10 10.45833'
        '-6 -0.00101 1 -1.74593 3 4.74593 10 3.00101'
        '-10 2.02970 0 2.00000 10 2.02970'
        '-1000 4.97030 -100 3.50000 0 2.00000 100 3.50000 1000 4.97030'
        '-20 -1.82329 -10 -1.68531 0 -1.50000 10 2.52797 20 2.22846'
        '-2 -0.5 0.25 2 0.5 0.25'
        '-2 0 -1 3 0 0 1 -3 2 0'
        '-2 0 -1 3 0 0 1 3 2 0'
        '-2 -4 -1 -0 0 -2 2 0'
        '-2 0 0 2 1 -0 2 -4'
        '-1.5 -4.921875 -0.5 0.703125 0.5 0.703125 1.5 -4.921875'
        '0 1 1 -0.5 2 0.2 3 -0.1 4 0.05882353'
        '-2 -2 -8 -1 2 -1 0 0 0 1 -2 1 2 2 8'
        '-10 -970 -1000 -5 -110 -125 0 0 0 5 110 125 10 970 1000'
        '9 2.6838023 -16.20 0 10 2.7537450 53.75 1'
        '2 0.3678794 0 3 0.2231302 1'
        '3 0.4000000 4 0.2352941'
    };
    assert(strcmp(regexprep(out,'\s+',' '),expected{n}))
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end

function checkValues206(source206,section206)
    entry206 = findall(groot,'Type','figure');
    old206 = get(groot,'DefaultFigureVisible');
    restore206 = onCleanup(@() finish(entry206,old206));
    set(groot,'DefaultFigureVisible','off')
    % 预先声明清单里的变量，避免将用作下标的 j 解析为虚数单位。
    x = 0; y = 0; j = 0;
    evalc(source206);
    switch section206
        case 1  % 两端都接近同一高度
            assert(isequal(q.XData,[-2 2]) && all(q.YData==1.2))
        case 2  % 两个方向的反正切
            assert(all(abs(p.YData)<pi/2) && abs(p.YData(1)+atan(12))<eps)
        case 3  % 隔开两支曲线
            assert(nnz(isnan(p.YData))==1 && isequal(y(k),[1 1 2 2.125]))
        case 4  % 振荡的幅度
            assert(all(abs(p.YData)<=1./x) && numel(q.XData)==4 && all(diff(q.YData)<0))
        case 5  % 从截距和重数到草图
            assert(isequal(q.YData,[0 -2 0]) && all(y(x<2)<=0) && all(y(x>2)>0))
        case 6  % 进入目标带
            assert(abs(q.XData^2-7)<2e-15 && q.YData==1.5 && p.YData(301)>1.5 && p.YData(401)<1.5 && p.YData(601)==-2)
        case 7  % 从两支曲线读到实点
            assert(isequal(l.XData(k),[1 3]) && all(l.YData(k)==5) && nnz(isnan(l.YData))==1 && p.XData==2 && p.YData==1)
        case 8  % 沿三个分支各读一点
            assert(isequal(l.YData(k),[3 2 -3]) && nnz(isnan(l.XData))==2 && y(x==2.99)>100 && y(x==3.01)<-100)
        case 9  % 两点与两个水平极限
            assert(isequal(p.XData,[-2 2]) && isequal(p.YData,[2 4]) && all(l.YData>1 & l.YData<5))
        case 10  % 断口两边不连线
            assert(isscalar(j) && isnan(l.YData(j)) && max(abs(l.YData(k)-[3 202 -198]))<1e-9)
        case 11  % 两种断口分别验方向
            assert(nnz(isnan(l.YData))==2 && isequal(b(k),[2 2 2 4]) && all(y(x==-3.1 | x==-2.9)>100) && y(x==1.9)<0 && y(x==2.1)>0)
        case 12  % 比较曲线与斜线的高度
            assert(isequal(l.YData(k),[-9.5 -5 7 11.5]) && nnz(isnan(l.XData))==1 && y(x==0.99)<-100 && y(x==1.01)>100)
        case 13  % 用对称点核对奇性
            assert(nnz(isnan(l.XData))==2 && isequal(y(k),-fliplr(y(k))) && l.YData(x==2.9)>0 && l.YData(x==3.1)<0 && y(x==0)==0)
        case 14  % 曲线之外的两次赋值
            assert(isequal(p.YData,[1 5]) && o.XData==4 && o.YData==3 && l.YData(x==4)==3 && nnz(isnan(l.YData))==1)
        case 15  % 先看头十个单位
            assert(isequal(p.YData,[0 1/3 4/9 1/3]) && l.YData(1001)>0 && max(l.YData)>4/9)
        case 16  % 放大幂的百分位
            assert(isequal(l.XData(k),[1 4 8 16]) && v(1)<-0.5 && v(1501)>0.8 && v(1501)<0.9)
        case 17  % 对数分母在半点换号
            assert(isequal(l.XData(isnan(l.YData)),.5) && l.YData(99)>3.6 && l.YData(101)<-3.6 && l.YData(200)==0)
        case 18  % 两个分母分开判断
            assert(l.XData(1000)==1 && isnan(l.YData(1000)) && l.YData(1)>3 && l.YData(800)>10 && l.YData(1200)<-9)
        case 19  % 相加后的剩余高度
            assert(l.XData(1)==-20 && l.YData(1)>-3 && l.YData(1)<-2.94 && l.YData(2001)==sqrt(13))
        case 20  % 两条根式的差逐渐变平
            assert(l.YData(1)==sqrt(10)-sqrt(5) && l.XData(4001)==40 && l.YData(4001)>3.95 && l.YData(4001)<4)
        case 21  % 一次分式的两条渐近线
            assert(isequal(l.XData(isnan(l.YData)),-2) && isequal(l.YData(m),[4 11 -5 2]))
        case 22  % 两个极点把曲线分成三支
            assert(isequal(l.XData(isnan(l.YData)),[-2 2]) && isequal(l.YData(m),[3 -2 -1 -2 3]))
        case 23  % 两处断笔只有一个极点
            assert(isequal(l.XData(isnan(l.YData)),[-2 2]) && o.XData==-2 && o.YData==1 && l.YData(x==1)==-5 && l.YData(x==3)==11)
        case 24  % 四次分母的两个实零点
            assert(isequal(l.XData(isnan(l.YData)),[-1 1]) && all(l.YData(abs(x)<1)>=7) && max(abs(l.YData(m)-[-2.6 7 -2.6]))<1e-13)
        case 25  % 两端的高度都没有停下
            assert(isequal(l.XData(isnan(l.YData)),[-2 2]) && l.YData(x==0)==-1 && l.YData(x==-10)<-10 && l.YData(x==10)>10)
        case 26  % 横轴也是一条水平渐近线
            assert(isequal(l.XData(isnan(l.YData)),2) && all(l.YData(x<2)<0) && all(l.YData(x>2)>3))
        case 27  % 先看中心附近
            assert(min(l.YData)==2 && max(l.YData)<2.03 && max(abs(l.XData))==10)
        case 28  % 再看更远的范围
            assert(all(l.YData(abs(x)==100)==3.5) && all(l.YData(abs(x)==1000)>4.97) && all(l.YData<5))
        case 29  % 根式商在两端的符号
            assert(isequal(l.XData(isnan(l.YData)),2) && all(l.YData(x<2)<0) && all(l.YData(x>2)>0) && l.YData(x==0)==-1.5)
        case 30  % 整数幂的五种走向
            assert(isequal(p(4).YData(k),[-0.5 0.5]) && isequal(p(5).YData(k),[0.25 0.25]) && isnan(p(4).YData(301)) && p(2).YData(301)==0)
        case 31  % 三个交点都穿过横轴
            assert(isequal(p.XData(k),u) && isequal(p.YData(k),[0 3 0 -3 0]))
        case 32  % 原点两侧的高度同号
            assert(isequal(p.XData(k),u) && isequal(p.YData(k),[0 3 0 3 0]))
        case 33  % 平方因子把一次穿越变成接触
            assert(isequal(p.XData(k),u) && isequal(p.YData(k),[-4 0 -2 0]))
        case 34  % 三重根两侧仍然变号
            assert(isequal(p.XData(k),u) && isequal(p.YData(k),[0 2 0 -4]))
        case 35  % 只连五个零点会漏掉四段起伏
            assert(isequal(p.XData(k),u) && isequal(p.YData(k),[-4.921875 0.703125 0.703125 -4.921875]))
        case 36  % 偏差缩小仍能反复穿过水平线
            assert(isequal(p.XData(k),0:4) && max(abs(p.YData(k)-2-[1 -1/2 1/5 -1/10 1/17]))<1e-14)
        case 37  % 近看两条曲线
            assert(isequal(p(1).YData(k),[-2 2 0 -2 2]) && isequal(p(2).YData(k),p(1).XData(k).^3))
        case 38  % 放大横纵范围后再比较
            assert(isequal(p(1).YData(k),[-970 -110 0 110 970]) && isequal(p(2).YData(k),p(1).XData(k).^3))
        case 39  % 曲线过门限和记录达标
            assert(isequal(p.XData,[9 10]) && p.YData(1)<-16 && p.YData(2)>53 && ceil(4*log(10))==10)
        case 40  % 虚线上的值能否计入
            assert(isequal(p.XData(k),[2 3]) && v(1)>0.25 && v(2)<0.25 && 2*log(4)>2 && 2*log(4)<3)
        case 41  % 误差何时保持在虚线下方
            assert(isequal(p.XData(k),[3 4]) && max(abs(p.YData(k)-[2/5 4/17]))<1e-14 && p.YData(351)>0.25)
    end
end
