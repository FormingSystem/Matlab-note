function logText = check_plot310a(folder)
% 逐节和整份运行，复查坐标、曲线、切点、斜率和回显。指定新目录时导出各图。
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
    source = fileread(fullfile(here,'plot310a.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==3)
    logText = sprintf('第二篇 3.10　线性近似与微分　U05、U06\nMATLAB R%s，plot310a.m 分节实测\n', ...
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
    fprintf('PLOT310A_OK sections=2\n')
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
        verifyPanels(ax,n)
        if ~isempty(folder)
            file = fullfile(folder,sprintf('plot310a_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {'x = 4.0 y = 0.0 L = 1.0','x = -16.0 y = -2.0 L = 0.6667'};
    assert(strcmp(regexprep(strtrim(out),'\s+',' '),expected{n}))
end

function verifyPanels(ax,n)
    assert(isscalar(ax))
    p = flipud(findobj(ax,'Type','line'));
    assert(numel(p)==3 && p(3).XData==0 && p(3).YData==2)
    x = p(1).XData;
    y = p(1).YData;
    L = p(2).YData;
    assert(all(diff(x)>0) && isequal(x,p(2).XData))
    assert(all(isfinite([x y L])) && all(abs(y(x==0)-2)<1e-10) && nnz(x==0)==1)
    if n==1
        assert(x(1)==-6 && x(end)==4 && all(y>=0))
        assert(max(abs(y.^2+x-4))<1e-10)
        assert(max(abs((L-y)-(y-2).^2/4))<1e-10)
        slope = -1/4;
    else
        assert(x(1)==-16 && abs(x(end)-13.952)<1e-10)
        assert(max(abs(y.^3-x-8))<1e-10 && nnz(y==0)==1)
        assert(max(abs((L-y)-(y-2).^2.*(y+4)/12))<1e-10)
        slope = 1/12;
    end
    assert(max(abs(L-2-slope*x))<1e-10 && ~any(L<y-1e-10))
    assert(strcmp(p(2).LineStyle,'--'))
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
