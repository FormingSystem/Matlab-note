function logText = check_graph306a(folder)
% 逐节和整份运行，复查坐标、曲线、切点、切线和回显。指定新目录时导出各图。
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
    source = fileread(fullfile(here,'graph306a.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==3)
    logText = sprintf('第二篇 3.6　对数函数与反三角函数的导数　L41 与 L42\nMATLAB R%s，graph306a.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,2);
    for n = 1:2
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:2,''),strjoin(outputs,newline)))
    fprintf('GRAPH306A_OK sections=2\n')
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
            file = fullfile(folder,sprintf('graph306a_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        'x = 1 slope = 0.15853 x = 2 slope = -0.40930 x = 3 slope = 0.19221'
        'x = 1.00000 y = 0.00000 x = 1.64872 y = 0.18394'
    };
    assert(strcmp(regexprep(strtrim(out),'\s+',' '),expected{n}))
end

function verifyPanels(fig,ax,n)
    p = flipud(findobj(ax,'Type','line'));
    assert(isscalar(ax) && strcmp(p(1).LineStyle,'-') && strcmp(p(2).LineStyle,'--'))
    labels = findobj(fig,'Type','legend');
    x = p(1).XData;
    y = p(1).YData;
    assert(isscalar(labels) && all(diff(x)>0) && all(x>0))
    for k = 1:numel(p)
        assert(all(ax.XLim(1)<p(k).XData & p(k).XData<ax.XLim(2)))
        assert(all(ax.YLim(1)<p(k).YData & p(k).YData<ax.YLim(2)))
    end
    if n==1
        assert(numel(p)==2 && isequal(x,0.5:0.005:6,p(2).XData))
        assert(isequal(labels.String(:),{'原函数';'导函数'}))
        d = p(2).YData;
        assert(all(abs(y-log(x)-cos(x))<1e-12))
        assert(all(abs(x.*(d+sin(x))-1)<1e-12))
        assert(isequal(sign(interp1(x,d,[1 2 3])),[1 -1 1]))
        assert(all(abs((y(3:end)-y(1:end-2))/0.01-d(2:end-1))<7e-5))
    else
        assert(numel(p)==4 && isequal(x,0.75:0.0025:3))
        assert(isequal(labels.String(:),{'原函数';'斜率为 1';'斜率为 0'}))
        assert(all(abs(y.*x.^2-log(x))<1e-12))
        assert(strcmp(p(3).LineStyle,':') && strcmp(p(4).Marker,'o'))
        u = p(4).XData;
        v = p(4).YData;
        assert(all(abs(u-[1 exp(0.5)])<1e-12) && all(abs(v-[0 exp(-1)/2])<1e-12))
        slopes = (1-2*log(u))./u.^3;
        for j = 1:2
            t = p(j+1).XData;
            z = p(j+1).YData;
            assert(t(1)<u(j) && u(j)<t(2))
            assert(all(abs(z-v(j)-slopes(j)*(t-u(j)))<1e-12))
        end
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
