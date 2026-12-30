function logText = check_graph307a(folder)
% 逐节和整份运行，复查坐标、曲线、运动方向、断点和回显。指定新目录时导出各图。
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
    source = fileread(fullfile(here,'graph307a.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==9)
    logText = sprintf('第二篇 3.7　自然科学和社会科学中的变化率　V01～V08\nMATLAB R%s，graph307a.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,8);
    for n = 1:8
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:8,''),strjoin(outputs,newline)))
    fprintf('GRAPH307A_OK sections=8\n')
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
            data = findobj(ax(j),'Type','line');
            assert(~isempty(data))
            for p = reshape(data,1,[])
                assert(isreal(p.XData) && isreal(p.YData) && numel(p.XData)==numel(p.YData))
                assert(any(isfinite(p.XData) & isfinite(p.YData)))
            end
            assert(~isempty(ax(j).XLabel.String) && ~isempty(ax(j).YLabel.String))
        end
        verifyPanels(fig,ax,n)
        if ~isempty(folder)
            file = fullfile(folder,sprintf('graph307a_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        'step (m) = 7.00000 step (m) = -32.00000 step (m) = 7.00000'
        'step (m) = 2.00000 step (m) = -0.80000'
        'step (m) = 2.00000 step (m) = -4.00000 step (m) = 2.00000'
        'step (m) = 0.54134 step (m) = -0.45211'
        't = 2 A = 3.00 B = 0.00'
        't = 2 A = 2.00 B = -1.00'
        'vertices = 6'
        'open segments = 5'
    };
    assert(strcmp(regexprep(strtrim(out),'\s+',' '),expected{n}))
end

function verifyPanels(fig,ax,n)
    left = arrayfun(@(a) a.Position(1),ax);
    [~,order] = sort(left);
    ax = ax(order);
    if n<=4
        assert(numel(ax)==3)
        y = zeros(3,601);
        for j = 1:3
            p = findobj(ax(j),'Type','line');
            assert(isscalar(p) && isequal(p.XData,0:0.01:6))
            y(j,:) = p.YData;
            assert(min(y(j,:))>ax(j).YLim(1) && max(y(j,:))<ax(j).YLim(2))
        end
        % 位置和速度分别差分，与同面板时刻的速度和加速度核对。
        check = (y(1:2,3:end)-y(1:2,1:end-2))/0.02;
        assert(all(abs(check-y(2:3,2:end-1))<1e-3,'all'))
        times = {[0 1 5 6],[0 2 6],[0 1.5 4.5 6],[0 2 6]};
        idx = 1+100*times{n};
        x = y(1,idx);
        assert(all(abs(y(2,idx(2:end-1)))<1e-12))
        arrows = findall(fig,'Type','arrow');
        assert(numel(arrows)==numel(x)-1)
        [~,seq] = sort(arrayfun(@(a) a.Y(1),arrows),'descend');
        for j = 1:numel(arrows)
            q = arrows(seq(j));
            assert(diff(q.Y)==0 && sign(diff(q.X))==sign(x(j+1)-x(j)))
            assert(abs(diff(q.X)/0.48*(max(x)-min(x))-(x(j+1)-x(j)))<1e-9)
        end
    elseif n<=6
        assert(numel(ax)==2)
        t = 0:0.005:4;
        if n==5
            expected = [3+2*t-t.^2;t.^2-2*t];
        else
            expected = [t.^3-6*t.^2+9*t;t.^3-6*t.^2+12*t-9];
        end
        for j = 1:2
            p = findobj(ax(j),'Type','line');
            assert(isscalar(p) && isequal(p.XData,t))
            assert(max(abs(p.YData-expected(j,:)))<1e-12)
        end
    else
        t = [0 2 3 4 6 8];
        v = [-2 2 2 0 0 -2];
        p = flipud(findobj(ax,'Type','line'));
        if n==7
            assert(isscalar(p) && isequal(p.XData,t) && isequal(p.YData,v))
        else
            assert(numel(p)==5)
            for j = 1:5
                assert(isequal(p(j).XData,t(j:j+1)) && strcmp(p(j).Marker,'o'))
                assert(isequal(p(j).MarkerFaceColor,[1 1 1]))
                assert(all(p(j).YData*diff(p(j).XData)==diff(v(j:j+1))))
            end
        end
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
