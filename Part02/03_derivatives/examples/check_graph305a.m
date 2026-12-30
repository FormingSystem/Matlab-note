function logText = check_graph305a(folder)
% 逐节和整份运行，复查坐标、等值线、切点、切线和回显。指定新目录时导出各图。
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
    source = fileread(fullfile(here,'graph305a.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==5)
    logText = sprintf('第二篇 3.5　隐函数求导法　习题图\nMATLAB R%s，graph305a.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,4);
    for n = 1:4
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:4,''),strjoin(outputs,newline)))
    fprintf('GRAPH305A_OK sections=4\n')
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
            file = fullfile(folder,sprintf('graph305a_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        'P: 0.0000 1.0000 m = 1.00000'
        'P: 4.4721 2.0000 m = -0.34401'
        'P: 2.4495 1.4142 m = 0.00000'
        'P: 0.0000 -3.0000 m = 0.00000'
    };
    assert(strcmp(regexprep(strtrim(out),'\s+',' '),expected{n}))
end

function verifyPanels(~,ax,n)
    p = flipud(findobj(ax,'Type','line'));
    z = findobj(ax,'Type','contour');
    assert(isscalar(ax) && isscalar(z) && numel(p)==2)
    assert(all(z.LevelList==0) && ~isempty(z.ContourMatrix))
    assert(strcmp(p(1).LineStyle,'--') && strcmp(p(2).Marker,'o'))
    a = p(2).XData; b = p(2).YData;
    u = p(1).XData; v = p(1).YData;
    assert(isscalar(a) && isscalar(b) && numel(u)==2 && u(1)<a && u(2)>a)
    m = diff(v)/diff(u);
    points = [0 1; 2*sqrt(5) 2; sqrt(6) sqrt(2); 0 -3];
    assert(all(abs([a b]-points(n,:))<1e-12) && abs(interp1(u,v,a)-b)<1e-12)
    assert(all(ax.XLim(1)<u & u<ax.XLim(2)) && all(ax.YLim(1)<v & v<ax.YLim(2)))
    switch n
        case 1
            F = @(x,y) x.^2+y.^2-(x.^2+y.^2-x).^2;
        case 2
            F = @(x,y) x.^2.*y.^2-(y+2).^2.*(9-y.^2);
        case 3
            F = @(x,y) (x.^2+y.^2).^2-16*(x.^2-y.^2);
        case 4
            F = @(x,y) y.^2.*(y.^2-9)-x.^2.*(x.^2-10);
    end
    X = z.XData; Y = z.YData;
    if isvector(X), [X,Y] = meshgrid(X,Y); end
    assert(isequal(z.ZData,F(X,Y)))
    % 沿所画直线挪动时，原式残差的一阶项消失，另验纵向系数非零。
    h = 1e-5;
    assert(abs(F(a,b))<1e-11 && abs(F(a,b+h)-F(a,b-h))>h)
    assert(abs(F(a+h,b+m*h)-F(a-h,b-m*h))<1e-11)
    assert(abs(b+m*(u(1)-a)-v(1))<1e-11)
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
