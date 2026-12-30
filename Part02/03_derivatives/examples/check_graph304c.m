function logText = check_graph304c(folder)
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
    source = fileread(fullfile(here,'graph304c.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==7)
    logText = sprintf('第二篇 3.4　链式法则　练习 C81～C102\nMATLAB R%s，graph304c.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,6);
    for n = 1:6
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:6,''),strjoin(outputs,newline)))
    fprintf('GRAPH304C_OK sections=6\n')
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
            file = fullfile(folder,sprintf('graph304c_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        't = 0 s s = 0 mm v = 28.27433 mm/s'
        'plot step = 0.005 min'
        'forecast = 308.72244 observed = 297 error = 11.72244'
        'excluded from derivative: -1.570796 0.000000 1.570796'
        'at x = 0: left slope = -2 right slope = 2'
        'a = 1 c = -0.442695 a-c = 1.442695 a = 2 c = 0.557305 a-c = 1.442695'
    };
    assert(strcmp(regexprep(strtrim(out),'\s+',' '),expected{n}))
end

function verifyPanels(fig,ax,n)
    assert(numel(ax)==1+ismember(n,[1 4 5]))
    [~,order] = sort(arrayfun(@(a) a.Position(1),ax));
    ax = ax(order);
    p = flipud(findobj(ax(1),'Type','line'));
    if numel(ax)==2
        q = flipud(findobj(ax(2),'Type','line'));
    end
    switch n
        case 1
            t = p.XData;
            assert(isequal(t,q.XData) && t(1)==0 && t(end)==2)
            assert(max(abs(p.YData-3*exp(-t).*sin(3*pi*t)))<1e-12)
            assert(max(abs(q.YData+p.YData-9*pi*exp(-t).*cos(3*pi*t)))<1e-12)
        case 2
            assert(all(diff(p(1).YData)>0))
            assert(p(2).XData(2)==p(3).XData && p(3).YData==0.9)
            % 标记在绘图折线上，图中不标出方程的解析解。
            assert(abs(interp1(p(1).XData,p(1).YData,p(3).XData)-0.9)<1e-12)
            assert(abs(p(3).XData-log(63)/0.8)<3e-6)
        case 3
            assert(isequal(p(2).XData,0:7) && p(3).XData==8 && p(4).XData==8)
            assert(isequal(p(2).YData,[120 134 153 173 191 219 242 274]))
            assert(p(3).YData==p(1).YData(end) && p(4).YData==297)
            assert(abs(p(3).YData-p(4).YData-11.72244)<5e-6)
            assert(isscalar(findobj(fig,'Type','legend')))
        case 4
            assert(numel(q)==5 && all(q(end).MarkerFaceColor==1))
            assert(isequal(q(5).XData,[-1 0 1 -1 0 1]*pi/2))
            assert(isequal(q(5).YData,[-2 -2 -2 2 2 2]))
            for j = 1:4
                x = p(j).XData;
                assert(isequal(x,q(j).XData))
                assert(max(abs(p(j).YData-abs(sin(2*x))))<1e-12)
                u = 2:numel(x)-1;
                assert(max(abs(q(j).YData(u)-2*cos(2*x(u)).*sign(sin(2*x(u)))))<1e-12)
            end
        case 5
            assert(max(abs(p.YData-sin(2*abs(p.XData))))<1e-12)
            assert(isequal(q(1).XData,-q(2).XData) && isequal(q(1).YData,-q(2).YData))
            assert(all(q(3).XData==0) && all(q(3).MarkerFaceColor==1))
            assert(isequal(q(3).YData,[-2 2]))
        case 6
            a = p(4).XData;
            assert(isequal(a,[1 2]) && isequal(p(4).YData,[1 2]))
            assert(max(abs(a-p(5).XData-1/log(2)))<1e-12 && all(p(5).YData==0))
            for j = 1:2
                assert(abs(interp1(p(j+1).XData,p(j+1).YData,a(j))-p(4).YData(j))<1e-12)
            end
            assert(isscalar(findobj(fig,'Type','legend')))
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
