function logText = check_graph304b(folder)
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
    source = fileread(fullfile(here,'graph304b.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==8)
    logText = sprintf('第二篇 3.4　链式法则　习题图\nMATLAB R%s，graph304b.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,7);
    for n = 1:7
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:7,''),strjoin(outputs,newline)))
    fprintf('GRAPH304B_OK sections=7\n')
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
            file = fullfile(folder,sprintf('graph304b_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        'gap at -1, 0, 1: 0.47681 0.00000 -0.47681'
        'height at -2, 0, 2: 4 0 4'
        'slope at -1.9, 0, 1.9: -5.1561 2.0000 -5.1561'
        'slope at 0: 1.50 at pi/2: 3.06e-17'
        'f segments: -1 2 -0.5 g segments: 2 -1 1'
        'at x = 1.0 and 2.5: -1.00 0.50'
        'f(2) = 4 tangent slope = -1'
    };
    assert(strcmp(regexprep(strtrim(out),'\s+',' '),expected{n}))
end

function verifyPanels(fig,ax,n)
    assert(isscalar(ax) && numel(findobj(fig,'Type','legend'))==(n~=6))
    p = flipud(findobj(ax,'Type','line'));
    x = p(1).XData;
    y = p(1).YData;
    if n~=6
        assert(strcmp(p(2).LineStyle,'--'))
        t = p(2).XData;
        z = p(2).YData;
    end
    switch n
        case 1
            assert(all(abs(y-2-2*tanh(x))<1e-12) && isequal(x,t) && all(z==2*x+2))
            assert(all(y(x<0)>z(x<0)) && all(y(x>0)<z(x>0)))
            assert(p(3).XData==0 && p(3).YData==2)
        case 2
            assert(max(abs(y.^2+(x.^2-4).^2-16))<1e-12 && all(y>=0))
            assert(isequal(x(y==4),[-2 2]) && all(z==4) && isequal(x,t))
            assert(isequal(p(3).XData,[-2 2]) && all(p(3).YData==4))
            assert(all(y([1 end])==0) && abs(y(x==0.01)/0.01-sqrt(8))<2e-5)
        case 3
            assert(isequal(x(2:end-1),t) && all(isfinite(z)) && all(abs(t)<2))
            assert(isequal(p(3).XData,[-2 2]) && all(p(3).YData==0))
            assert(max(abs(y.^2-(4-x.^2).*x.^2))<1e-12 && all(x.*y>=0))
            assert(all((z>0)==(abs(t)<sqrt(2))) && all(z([1 end])<min(ax.YLim)))
        case 4
            assert(isequal(x,t) && all(abs(sin(x+sin(x).*cos(x)/2)-y)<1e-12))
            assert(all(abs(gradient(y,x)-z)<0.0001))
            assert(z(x==0)==1.5 && max(abs(z([251 751])))<1e-14)
            % 除两个水平切点，内层斜率为 1 的四点也无法检出漏乘。
            same = abs(z-cos(x+0.25*sin(2*x)))<1e-12;
            assert(isequal(find(same(:)).',[126 251 376 626 751 876]))
            assert(all(abs(z([126 376 626 876]))>0.4))
        case 5
            assert(isequal(x,[-1 0 2 6]) && isequal(y,[1 0 4 2]))
            assert(isequal(t,[-1 0 3 6]) && isequal(z,[2 4 1 4]))
            assert(max(abs(interp1(x,y,[1 3])-[2 3.5]))<1e-12 && abs(interp1(t,z,1)-3)<1e-12)
            h = 0.01;
            points = 1+[-h 0 h];
            slopes = diff(interp1(t,z,interp1(t,z,points)))/h;
            assert(max(abs(slopes-[-1 1]))<1e-12)
        case 6
            assert(all(abs(y-(4-2*x+x.^2/2))<1e-12))
            assert(max(abs(interp1(x,y,[0.5 1 1.5 2 2.5 3])-[3.125 2.5 2.125 2 2.125 2.5]))<1e-12)
        case 7
            assert(isequal(x,t) && all(abs(t+z-6)<1e-12) && all(y>=z))
            assert(isequal(x(y==z),2) && p(3).XData==2 && p(3).YData==4)
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
