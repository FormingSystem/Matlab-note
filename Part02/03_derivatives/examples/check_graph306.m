function logText = check_graph306(folder)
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
    source = fileread(fullfile(here,'graph306.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==9)
    logText = sprintf('第二篇第 3 章　3.6 对数与反三角函数\nMATLAB R%s，graph306.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,8);
    for n = 1:8
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        assert(~isempty(outputs{n}))
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:8,''),strjoin(outputs,newline)))
    fprintf('GRAPH306_OK sections=8\n')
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
            file = fullfile(folder,sprintf('graph306_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function verifyPanels(fig,n)
    ax = findall(fig,'Type','axes');
    assert(isscalar(ax) && strcmp(ax.YLabel.String,'y'))
    assert(strcmp(ax.XLabel.String,'h')==(n==4))
    assert(strcmp(ax.XAxisLocation,'origin') && strcmp(ax.YAxisLocation,'origin'))
    assert(isscalar(findall(ax,'Tag','xArrow')) && isscalar(findall(ax,'Tag','yArrow')))
    lg = findall(fig,'Type','legend');
    assert(isscalar(lg) && numel(lg.String)==2)
    ln = flipud(findobj(ax,'Type','line'));
    x = ln(1).XData; a = ln(1).YData; b = ln(2).YData;
    assert(strcmp(ln(2).LineStyle,'--'))
    if ~ismember(n,[4 7]), assert(isequaln(x,ln(2).XData)), end
    assert(isequal(isnan(a),isnan(x)))
    switch n
        case 1
            assert(all(x>1) && max(abs(a-log(x+2)+log(x-1)/2))<1e-12)
            assert(max(abs(b-(x-4)./(2*(x-1).*(x+2))))<1e-12)
            assert(isequal(ln(3).XData,[4 4]) && all(b(x<4)<0) && all(b(x>4)>0))
        case 2
            assert(nnz(isnan(x))==1 && isequaln(a,fliplr(a)) && isequaln(b,-fliplr(b)))
            assert(all(abs(x(~isnan(x)))>=0.25) && isequaln(b,1./x))
        case 3
            assert(max(abs(a-exp(2*x.*log(x))))<1e-12)
            [~,i] = min(a);
            assert(abs(x(i)-exp(-1))<eps && abs(b(i))<1e-12)
        case 4
            assert(nnz(isnan(x))==1 && isnan(x(601)) && ~any(x==0))
            assert(all(a(x<0)>exp(1)) && all(a(x>0)<exp(1)))
            assert(all(b==exp(1)) && ln(3).XData==0 && ln(3).YData==exp(1))
        case 5
            assert(max(abs(tan(a)-x))<1e-12 && max(abs(b-cos(a).^2))<1e-12)
        case 6
            assert(all(x<=-1) && all(diff(a)>0) && all(diff(b)<0))
            assert(all(abs(sec(a)-x)<1e-12) && all(abs(sec(b)-x)<1e-12))
        case 7
            assert(nnz(isnan(x))==1 && isnan(x(601)) && x(602)==0)
            u = ln(2).XData; assert(all(diff(u)>0) && b(u==0)==pi/2)
            assert(a(602)==pi/2 && all(abs(b(u<0)-a(x<0)-pi)<1e-12))
            assert(all(abs(b(u>0)-a(x>0))<1e-12))
            assert(ln(3).YData==-pi/2 && ln(4).YData==pi/2)
        case 8
            assert(a(x==0)==pi/2 && b(x==0)==pi/2 && all(a(x~=0)<b(x~=0)))
            assert(max(abs(a-asin(1-x.^2)))<1e-12 && max(abs(b-asin(1-x.^4)))<1e-12)
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
