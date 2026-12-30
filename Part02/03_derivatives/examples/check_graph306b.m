function logText = check_graph306b(folder)
% 逐节和整份运行，复查坐标、曲线、标记、交点和回显。指定新目录时导出各图。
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
    source = fileread(fullfile(here,'graph306b.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==4)
    logText = sprintf('第二篇 3.6　对数函数与反三角函数的导数　练习绘图\nMATLAB R%s，graph306b.m 分节实测\n', ...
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
    fprintf('GRAPH306B_OK sections=3\n')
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
            file = fullfile(folder,sprintf('graph306b_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        'L79 a = 1.5161 height = 1.1222'
        'L80 zeros = 0 and 2 d(1) = 0'
        'L82 A(-2)/pi = 1.333 B(-2)/pi = 0.667'
    };
    assert(strcmp(regexprep(strtrim(out),'\s+',' '),expected{n}))
end

function verifyPanels(~,ax,n)
    assert(numel(ax)==2)
    [~,order] = sort(arrayfun(@(a) a.Position(1),ax));
    ax = ax(order);
    p = flipud(findobj(ax(1),'Type','line'));
    q = flipud(findobj(ax(2),'Type','line'));
    x = p(1).XData;
    y = p(1).YData;
    z = q(1).XData;
    d = q(1).YData;
    assert(isequal(ax(1).XLim,ax(2).XLim))
    switch n
        case 1
            assert(isequal(x([1 end]),[-2 2]) && isequal(z,x(2:end-1)))
            assert(max(abs(y-sqrt(4-x.^2).*asin(x/2)))<1e-12)
            assert(max(abs(d-1+z.*asin(z/2)./sqrt(4-z.^2)))<1e-12)
            assert(isequal(p(3).XData,[-2 2]) && all(p(3).YData==0))
            assert(isequal(p(2).XData,q(2).XData) && all(q(2).YData==0))
            a = p(2).XData;
            assert(max(abs(a.*asin(a/2)-sqrt(4-a.^2)))<1e-10)
            assert(abs(p(2).YData(2)-1.1222)<5e-5 && p(2).YData(1)<0)
        case 2
            assert(isequal(x,z) && max(abs(tan(y)-x.^2+2*x))<1e-12)
            assert(max(abs(d-(2*x-2)./(1+tan(y).^2)))<1e-12)
            assert(isequal(sort(p(2).XData),[0 2]) && all(p(2).YData==0))
            assert(p(3).XData==1 && p(3).YData==-pi/4 && q(2).XData==1 && q(2).YData==0)
        case 3
            assert(isequaln(x,z) && nnz(isnan(x))==1 && isequal(isnan(x),isnan(y)) && isequal(isnan(z),isnan(d)))
            k = find(isnan(x));
            assert(x(k-1)==-1 && x(k+1)==1)
            ok = ~isnan(x);
            assert(max(abs(sec(pi*y(ok))-x(ok)))<1e-10)
            assert(max(abs(sec(pi*d(ok))-x(ok)))<1e-10)
            assert(all(diff(y(x<0))<0) && all(diff(d(z<0))>0) && isequal(y(x>0),d(z>0)))
            assert(isequal(p(3).XData,[-2 2]) && isequal(q(3).XData,[-2 2]))
            assert(max(abs(3*p(3).YData-[4 1]))<1e-12 && max(abs(3*q(3).YData-[2 1]))<1e-12)
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
