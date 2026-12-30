function logText = check_graph307b(folder)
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
    source = fileread(fullfile(here,'graph307b.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==4)
    logText = sprintf('第二篇 3.7　自然科学和社会科学中的变化率　练习 V23～V43 绘图\nMATLAB R%s，graph307b.m 分节实测\n', ...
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
    fprintf('GRAPH307B_OK sections=3\n')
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
            file = fullfile(folder,sprintf('graph307b_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        'V29 t = 9 cubic = 47.0923 exp = 47.1590'
        'V30 t = 6 model = 1.1171 secant = 1.2500'
        'V36 first x = 0.01 slope = -132.231'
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
    if n~=3, assert(isequal(ax(1).XLim,ax(2).XLim)), end
    switch n
        case {1,2}
            assert(isequal(x,z) && isequal(x([1 end]),[0 12]))
            t = 0:2:12;
            assert(isequal(p(end-(n==1)).XData,t) && isequal(q(end).XData,t(2:end-1)))
            if n==1
                v = [20 24 27 34 41 54 70];
                assert(isequal(p(3).YData,v) && p(4).XData==9 && p(4).YData==47)
                assert(max(abs(p(2).YData-20*1.1.^x))<1e-12)
                assert(max(abs(q(2).YData-p(2).YData*log(1.1)))<1e-12)
            else
                v = [12 15 14 18 19 24 27];
                assert(isequal(p(2).YData,v))
            end
            % 用原始时间坐标独立拟合，防止漏除标准差。
            c = polyfit(t,v,n+2);
            assert(max(abs(y-polyval(c,x)))<1e-10)
            assert(max(abs(d-polyval(polyder(c),x)))<1e-10)
            assert(max(abs(q(end).YData-(v(3:end)-v(1:end-2))/4))<1e-12)
            assert(numel(findall(ax(1).Parent,'Type','legend'))==2)
        case 3
            assert(isequal(x([1 end]),[0 4]) && abs(z(1)-0.01)<1e-15)
            assert(max(abs(y-(40+8*sqrt(x))./(1+sqrt(x))))<1e-10)
            assert(max(abs(d.*sqrt(z).*(1+sqrt(z)).^2+16))<1e-10)
            assert(isequal(p(2).XData,[0 1]) && isequal(p(2).YData,[40 24]))
            assert(z(end)==0.25 && isequal(q(2).XData,z([1 end])) && isequal(q(2).YData,d([1 end])))
    end
    assert(all(y>=ax(1).YLim(1) & y<=ax(1).YLim(2)))
    assert(all(d>=ax(2).YLim(1) & d<=ax(2).YLim(2)))
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
