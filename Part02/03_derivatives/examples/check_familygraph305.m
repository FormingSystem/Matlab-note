function logText = check_familygraph305(folder)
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
    source = fileread(fullfile(here,'familygraph305.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==10)
    logText = sprintf('第二篇第 3 章　隐式曲线族\nMATLAB R%s，familygraph305.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,9);
    for n = 1:9
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        assert(~isempty(outputs{n}))
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:9,''),strjoin(outputs,newline)))
    fprintf('FAMILYGRAPH305_OK sections=9\n')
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
        verifyPanels(fig,n)
        if ~isempty(folder)
            file = fullfile(folder,sprintf('familygraph305_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function verifyPanels(fig,n)
    ax = findall(fig,'Type','axes');
    counts = [1 1 1 1 4 2 1 3 3];
    assert(numel(ax)==counts(n))
    for j = 1:numel(ax)
        assert(strcmp(ax(j).XLabel.String,'x') && strcmp(ax(j).YLabel.String,'y'))
        if ~ismember(n,[2 4])
            assert(strcmp(ax(j).XAxisLocation,'origin') && strcmp(ax(j).YAxisLocation,'origin'))
            assert(isscalar(findall(ax(j),'Tag','xArrow')) && isscalar(findall(ax(j),'Tag','yArrow')))
        end
    end
    if ismember(n,[1 2 3 4 7])
        curves = flipud(findobj(ax,'Type','contour'));
        C = [0 2];
        if n==3 || n==4, C = [0 2 5 10]; end
        lg = findobj(fig,'Type','legend');
        assert(isscalar(lg) && numel(lg.String)==numel(C)+(n==7))
        assert(numel(curves)==numel(C))
        steps = [0.02 0.001 0.02 0.0002 0 0 0.0002];
        for k = 1:numel(C)
            [x,y] = inspectGrid(ax,curves(k),steps(n),steps(n)/(1+3*(n==7)));
            if n==7
                F = (1-C(k))*y-x.^2+0.1*C(k)*x;
            else
                F = y.^2+(C(k)-16)*x.^2-2*x.^3-C(k)*(y.^3+11*y.^2+19*y+9);
            end
            assert(max(abs(F-curves(k).ZData),[],'all')<1e-10)
            assert(strcmp(lg.String{k},sprintf('c = %g',C(k))))
        end
        if n==1
            box = findobj(ax,'Type','rectangle');
            assert(isequal(box.Position,[-0.4 -1.18 0.8 0.36]))
        elseif n==2
            assert(isequal(ax.XLim,[-0.4 0.4]) && isequal(ax.YLim,[-1.18 -0.82]))
        elseif n==3
            assert(isequal(ax.XLim,[-10 4]) && isequal(ax.YLim,[-10 4]))
        elseif n==4
            assert(isequal(ax.XLim,[0.2 0.34]) && isequal(ax.YLim,[-1.16 -1.03]))
        else
            p = findobj(ax,'Type','line');
            assert(isequal(p.XData,[0 0.1]) && isequal(p.YData,[0 0.01]))
        end
        return
    end
    if n==5
        [~,idx] = sort(arrayfun(@(a) a.Position(1)-2*a.Position(2),ax));
        C = [1 0 -1/4 -4]; L = 3.4; rhs = 1;
    else
        [~,idx] = sort(arrayfun(@(a) a.Position(1),ax));
        if n==6
            C = [-1 -1]; L = 1.5; rhs = 1;
        else
            C = [-1/16 -1/4 -1]; L = 3*(n-7); rhs = 4;
        end
    end
    for j = 1:numel(ax)
        a = ax(idx(j));
        assert(isequal(a.XLim,[-L L]) && isequal(a.YLim,[-L L]))
        assert(isequal(a.DataAspectRatio,[1 1 1]))
        if j==2 && n~=5
            lines = findobj(a,'Type','line');
            assert(numel(lines)==4)
            fixed = [];
            for h = reshape(lines,1,[])
                if diff(h.XData)==0
                    assert(isequal(h.YData,[-L L]))
                    fixed(end+1,:) = [1 h.XData(1)]; %#ok<AGROW>
                else
                    assert(isequal(h.XData,[-L L]) && diff(h.YData)==0)
                    fixed(end+1,:) = [2 h.YData(1)]; %#ok<AGROW>
                end
            end
            assert(isequal(sortrows(fixed),[1 -1;1 1;2 -1;2 1].*[1 sqrt(rhs)]))
        else
            curve = findobj(a,'Type','contour');
            step = 0.01;
            if n==6, step = 0.2; end
            [x,y] = inspectGrid(a,curve,step,step);
            F = (1+C(j)*x.^2).*y.^2+x.^2-rhs;
            assert(max(abs(F-curve.ZData),[],'all')<1e-10)
            if n==6
                assert(abs(min(hypot(x-1,y-1),[],'all')-sqrt(0.02))<1e-12)
                % 理论曲线全由横竖线组成，粗网格的四个交叉处却出现斜边。
                v = curve.ContourMatrix;
                k = 1; corners = [];
                while k<size(v,2)
                    points = v(:,k+1:k+v(2,k));
                    slant = all(abs(diff(points,1,2))>0.03,1);
                    mids = (points(:,2:end)+points(:,1:end-1))/2;
                    corners = [corners sign(mids(:,slant))]; %#ok<AGROW>
                    k = k+v(2,k)+1;
                end
                assert(isequal(unique(corners.','rows'),[-1 -1;-1 1;1 -1;1 1]))
            elseif n>=8 && j==1
                % 在第一象限检查外支可见性，跳过每一条折线的标头。
                v = curve.ContourMatrix;
                k = 1; outside = false;
                while k<size(v,2)
                    points = v(:,k+1:k+v(2,k));
                    outside = outside || any(all(points>4,1));
                    k = k+v(2,k)+1;
                end
                assert(outside==(n==9))
            end
        end
    end
end

function [x,y] = inspectGrid(ax,c,dx,dy)
    assert(isscalar(c) && all(c.LevelList==0) && ~isempty(c.ContourMatrix))
    x = c.XData; y = c.YData;
    if ~isvector(x), x = x(1,:); end
    if ~isvector(y), y = y(:,1); end
    x = x(:).'; y = y(:);
    assert(max(abs(x([1 end])-ax.XLim))<1e-12 && max(abs(diff(x)-dx))<1e-12)
    assert(max(abs(y([1 end]).'-ax.YLim))<1e-12 && max(abs(diff(y)-dy))<1e-12)
    assert(isequal(size(c.ZData),[numel(y) numel(x)]))
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
