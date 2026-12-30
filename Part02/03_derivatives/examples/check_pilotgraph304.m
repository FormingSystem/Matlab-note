function logText = check_pilotgraph304(folder)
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
    restore = derivatives301_path(); %#ok<NASGU>
    here = fileparts(mfilename('fullpath'));
    source = fileread(fullfile(here,'pilotgraph304.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==4)
    logText = sprintf('第二篇 第 3 章　飞行员应该从哪里开始下降\nMATLAB R%s，pilotgraph304.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,3);
    for n = 1:3
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:3,''),strjoin(outputs,newline)))
    fprintf('PILOTGRAPH304_OK sections=3\n')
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
            if n<3
                assert(strcmp(ax(j).XAxisLocation,'origin') && strcmp(ax(j).YAxisLocation,'origin'))
                assert(isscalar(findall(ax(j),'Tag','xArrow')) && isscalar(findall(ax(j),'Tag','yArrow')))
            else
                assert(isequal(ax(j).XLim,[48 83]) && isequal(ax(j).YLim,[0 2100]))
                assert(numel(findobj(ax(j),'Type','patch'))==2)
            end
            data = findobj(ax(j),'Type','line');
            assert(~isempty(data))
            for p = reshape(data,1,[])
                assert(isreal(p.XData) && isreal(p.YData) && numel(p.XData)==numel(p.YData))
                assert(all(isfinite(p.XData) & isfinite(p.YData)))
            end
            assert(~isempty(ax(j).XLabel.String) && ~isempty(ax(j).YLabel.String))
        end
        verifyPanels(fig,ax,n)
        if ~isempty(folder)
            file = fullfile(folder,sprintf('pilotgraph304_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        'x (km) y (km) 104.7824 11.000 52.3912 5.500 0.0000 0.000'
        't (min) w (km/h) a (km/h^2) 0.000 -0.000 -1385.00 6.549 -75.585 0.00 13.098 -0.000 1385.00'
        'L = 60 km peaks = 864, 1200 km/h^2'
    };
    assert(strcmp(regexprep(strtrim(out),'\s+',' '),expected{n}))
end

function verifyPanels(fig,ax,n)
    % 先用米和秒重算理论下界，独立于绘图程序的千米和小时。
    speed = 480/3.6;
    limit = 1385*1000/3600^2;
    duration = sqrt(6*11000/limit);
    L = speed*duration/1000;
    assert(numel(ax)==1+(n==2))
    [~,order] = sort(arrayfun(@(a) a.Position(2),ax),'descend');
    ax = ax(order);
    p = flipud(findobj(ax(1),'Type','line'));
    x = p(1).XData;
    y = p(1).YData;
    switch n
        case 1
            assert(all(diff(x)<0) && abs(x(1)-L)<1e-12 && x(end)==0)
            assert(all(diff(y)<0) && all(abs(y-polyval([-22 33 0 0],x/L))<1e-12))
            assert(max(abs(p(2).XData-L*[1 0.5 0]))<1e-12)
            assert(max(abs(p(2).YData-[11 5.5 0]))<1e-12)
            arrow = findobj(ax,'Type','quiver');
            assert(isscalar(arrow) && arrow.UData<0 && arrow.VData==0)
        case 2
            q = flipud(findobj(ax(2),'Type','line'));
            assert(isequal(x,q(1).XData) && all(diff(x)>0))
            assert(x(1)==0 && abs(60*x(end)-duration)<1e-11)
            u = 60*x/duration;
            % 以经过时间的比例为输入，核对时间递增方向和两种输出的单位。
            assert(max(abs(y+66000*u.*(1-u)/duration*3.6))<1e-10)
            assert(max(abs(q(1).YData-1385*(2*u-1)))<1e-9)
            assert(max(abs(p(2).XData-duration/60*[0 0.5 1]))<1e-11)
            assert(isequal(p(2).XData,q(2).XData))
            assert(max(abs(p(2).YData-[0 min(y) 0]))<1e-10)
            assert(max(abs(q(2).YData-[-1385 0 1385]))<1e-9)
            for a = reshape(ax,1,[])
                m = findobj(a,'Type','constantline');
                assert(isscalar(m) && abs(m.Value-duration/120)<1e-11)
            end
        case 3
            assert(isequal(x,50:5:80) && isequal(p(2).XData,x))
            assert(strcmp(p(1).Marker,'o') && strcmp(p(2).Marker,'square'))
            assert(strcmp(p(1).LineStyle,'none') && strcmp(p(2).LineStyle,'none'))
            assert(isequal(p(3).YData,[1200 1200]) && isequal(p(4).XData,[60 60]))
            assert(max(abs(y-24./(x/360).^2))<1e-10)
            assert(max(abs(p(2).YData-48./(x/300).^2))<1e-10)
            assert(isequal(x(y<=1200 & p(2).YData<=1200),60:5:80))
            assert(y(3)==864 && p(2).YData(3)==1200)
            lg = findobj(fig,'Type','legend');
            assert(isequal(lg.String,{'第 1 组','第 2 组','共同上限'}))
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
