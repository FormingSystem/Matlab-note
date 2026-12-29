function logText = check_graph204(folder)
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
    source = fileread(fullfile(here,'graph204.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==21)
    logText = sprintf('第二篇 2.4　极限的严格定义\nMATLAB R%s，graph204.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,20);
    for n = 1:20
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        checkValues204(strjoin(lines(2:end),newline),n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:20,''),strjoin(outputs,newline)))
    fprintf('GRAPH204_OK sections=20\n')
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
            file = fullfile(folder,sprintf('graph204_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        '1.5 2.5 6'
        '1.75 2.25 6'
        '1.0 3.0'
        '-0.146305 0.5 0.217312 -0.5'
        '0.5 5.5 1.5 2.5'
        '-0.5 4 0.5 4'
        '-0.5 -4 0.5 -4'
        '1 2.5 2'
        '1 2.5 4'
        '2.25 6.25'
        '1.732051 2.236068'
        '2.645751 1.354249 5.196152 1.196152'
        '0.166667 0.523599 0.333333 1.047198'
        '0.090 0.475029 0.426429 0.045 0.231166 0.219016'
        '0.200 0.221403 0.181269 0.110 0.116278 0.104166'
        '0.0512711 20.4959'
        '25 0.1006790 100 0.0500837'
        '5.949843 -50.157234 6.049845 49.844719'
        '-1 -1 1 1 1 -1'
        '-0.09 -0.426429 0.09 0.475029'
    };
    assert(strcmp(regexprep(out,'\s+',' '),expected{n}))
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end

function checkValues204(source204,section204)
    entry204 = findall(groot,'Type','figure');
    old204 = get(groot,'DefaultFigureVisible');
    restore204 = onCleanup(@() finish(entry204,old204));
    set(groot,'DefaultFigureVisible','off')
    % 预先声明供下标 end 使用的名字，避免被解析成同名函数。
    x = 0; y = 0;
    evalc(source204);
    switch section204
        case 1  % 误差小于 1
            assert(isnan(l.XData(3)) && p.YData==6 && all(2*u-1==b) && all(abs(u-2)==0.5))
        case 2  % 误差小于 0.5
            assert(isnan(l.XData(3)) && p.YData==6 && all(2*u-1==b) && all(abs(u-2)==0.25))
        case 3  % 三次曲线上的局部问题
            assert(abs(x(391)-1)<1e-12 && abs(l.YData(391)-3)<1e-12)
        case 4  % 把中心移到原点再看两侧
            assert(max(abs(E(u)-[.5 -.5]))<1e-12 && abs(u(1))<u(2))
        case 5  % 下降直线的输入边界
            assert(all(7-3*u==b))
        case 6  % 两支都高于 4
            assert(isnan(l.XData(401)) && all(1*v(isfinite(v))>0) && all(1./z.^2==4))
        case 7  % 两支都低于 −4
            assert(isnan(l.XData(401)) && all(-1*v(isfinite(v))>0) && all(-1./z.^2==-4))
        case 8  % 折线与水平带
            assert(p.YData==2 && all(u==[1 2.5]) && isnan(l.XData(3)))
        case 9  % 折线上的孔和另给的点
            assert(p.YData==4 && all(u==[1 2.5]) && isnan(l.XData(3)))
        case 10  % 平方根曲线的两个交点
            assert(all(sqrt(u)==b))
        case 11  % 平方曲线的两个交点
            assert(max(abs(u.^2-b))<1e-13)
        case 12  % 先平方再找两侧交点
            assert(all(abs(u.^2+9-b.^2)<1e-12) && u(1)<4 && u(2)>4 && 4-u(1)>u(2)-4)
        case 13  % 正弦平方的局部区间
            assert(all(abs(u-[1 2]/6)<1e-14) && abs(y(151)-0.5)<1e-14)
        case 14  % 三次式在两侧的误差
            assert(all(abs(v-w-6*d.^2)<1e-13) && all(v<b) && all(v>w))
        case 15  % 指数商的两档误差
            assert(all(v<b) && all(v>w) && all(abs(expm1(2*d)./expm1(d)-2-v)<1e-13))
        case 16  % 对数倒数的右侧阈值
            assert(d>0.05 && d<0.052 && abs(1/log1p(d)-20)<1e-12 && all(diff(y)<0))
        case 17  % 两条分支跨过两道阈值
            assert(abs(d(1)-0.100678960395165)<1e-13 && all(abs(1./sin(2*d).^2-M)<1e-11))
        case 18  % 加热功率的正负偏差
            assert(all(abs(16*d+d.^2-b)<1e-13) && abs(p(1))>50 && p(2)<50 && p(2)>49)
        case 19  % 斜率符号与误差带
            assert(isequal(abs(r),[1 1]) && numel(findobj(ax,'Type','line'))==6)
        case 20  % 三次函数在中心两侧的偏差
            assert(isequal(p.XData,h) && max(abs(p.YData-((1+h).^3+2*(1+h)-3)))<1e-13 && max(abs(q.YData-[-0.426429 0.475029]))<1e-13)
    end
end
