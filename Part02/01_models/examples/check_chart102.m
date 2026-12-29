function logText = check_chart102(folder)
% 验证各节的对象和回显，再整份运行。指定新目录时另存九张结果图。
% SPDX-License-Identifier: Apache-2.0
    arguments
        folder (1,:) char = ''
    end
    if ~isempty(folder)
        assert(~isfile(folder) && ~isfolder(folder),'请指定尚未使用的目录。')
        mkdir(folder)
    end
    restore = domain901_path(); %#ok<NASGU>
    here = fileparts(mfilename('fullpath'));
    source = fileread(fullfile(here,'chart102.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==10)
    logText = sprintf('第二篇 1.2　数学模型：基本函数导引\nMATLAB R%s，chart102.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,numel(parts)-1);
    for j = 1:numel(outputs)
        lines = splitlines(strtrim(parts{j+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',j)))
        outputs{j} = replay(strjoin(lines(2:end),newline),j,folder);
        logText = [logText newline lines{1} newline outputs{j} newline]; %#ok<AGROW>
    end
    allOutputs = replay(source,0,'');
    compact = @(s) regexprep(strtrim(s),'\s+',' ');
    assert(strcmp(compact(allOutputs),compact(strjoin(outputs,newline))))
    fprintf('CHART102_OK sections=9\n')
end

function out = replay(source,n,folder)
    entry = findall(groot,'Type','figure');
    previous = get(groot,'DefaultFigureVisible');
    restore = onCleanup(@() finish(entry,previous)); %#ok<NASGU>
    set(groot,'DefaultFigureVisible','off')
    out = run_record_block(source);
    created = setdiff(findall(groot,'Type','figure'),entry);
    if n==0
        assert(numel(created)==9)
        return
    end
    assert(isscalar(created))
    ax = findobj(created,'Type','axes');
    assert(isscalar(ax) && strcmp(ax.XAxisLocation,'origin') && strcmp(ax.YAxisLocation,'origin'))
    arrows = [findall(ax,'Tag','xArrow'); findall(ax,'Tag','yArrow')];
    assert(numel(arrows)==2 && max(arrows(1).XData)>ax.XLim(2) ...
        && max(arrows(2).YData)>ax.YLim(2) && isscalar(findall(ax,'Tag','origin')))
    curves = findobj(ax,'Type','functionline');
    lines = findobj(ax,'Type','line');
    switch n
        case {1,2,6}
            I = [1 2 3 4];
            verifyPoints(findobj(lines,'Marker','o'),I,[2 9 18 32],false)
            if n==1
                assert(isempty(curves) && isscalar(lines))
            elseif n==2
                assert(isempty(curves) && numel(lines)==3)
                ends = findobj(lines,'LineStyle','--');
                fitLine = findobj(lines,'LineStyle','-');
                assert(isequal(ends.XData,I) && isequal(ends.YData,[2 12 22 32]))
                assert(isequal(fitLine.XData,I) && max(abs(fitLine.YData-[0.4 10.3 20.2 30.1]))<1e-12)
            else
                assert(numel(curves)==2 && numel(lines)==2)
                verifyPoints(findobj(lines,'Marker','diamond'),2.5,12.6,false)
                fitLine = findobj(curves,'LineStyle','--');
                square = findobj(curves,'LineStyle','-');
                assert(isequal(fitLine.XRange,[0 4]) && isequal(square.XRange,[0 4]))
                assert(max(abs(fitLine.Function([0 2.5 4])-[-9.5 15.25 30.1]))<1e-12)
                assert(max(abs(square.Function([0 2.5 4])-[0 6.25 16]*(712/354)))<1e-12)
            end
        case 3
            assert(isscalar(curves) && numel(lines)==2 && isequal(curves.XRange,[0 3]))
            verifyPoints(findobj(lines,'Marker','o'),[0 1 2],[18 16 10],false)
            arrival = findobj(lines,'Marker','diamond');
            assert(isscalar(arrival) && abs(arrival.XData-3)<1e-12 && arrival.YData==0)
            assert(max(abs(curves.Function(0:3)-[18 16 10 0]))<1e-12)
        case 4
            assert(isempty(curves) && numel(lines)==3)
            powers = {'-','--','-.'};
            for k = 1:3
                h = findobj(lines,'LineStyle',powers{k});
                assert(isscalar(h) && isequal(h.XData([1 end]),[-1.2 1.2]))
                assert(isequal(h.YData,h.XData.^(k+1)))
            end
        case 5
            assert(isempty(curves) && numel(lines)==2)
            f = findobj(lines,'LineStyle','-');
            g = findobj(lines,'LineStyle','--');
            x = f.XData;
            gap = find(isnan(x));
            assert(isscalar(gap) && all(x(1:gap-1)<0) && all(x(gap+1:end)>0))
            assert(isequal(x([1 end]),[-2 2]) && isequaln(g.XData,x))
            assert(isequaln(f.YData,1./x) && isequaln(g.YData,1./x.^2))
        case 7
            assert(isempty(curves) && numel(lines)==2)
            s = findobj(lines,'LineStyle','-');
            c = findobj(lines,'LineStyle','--');
            assert(isequal(s.XData,c.XData) && isequal(s.XData([1 end]),[0 2*pi]))
            assert(isequal(s.YData,sin(s.XData)) && isequal(c.YData,cos(c.XData)))
            assert(isequal(ax.XTick,(0:4)*pi/2))
        case 8
            assert(isempty(curves) && isscalar(lines))
            poles = findobj(ax,'Type','constantline');
            assert(isequal(sort([poles.Value]),[-pi/2 pi/2]))
            x = lines.XData;
            gaps = find(isnan(x));
            assert(numel(gaps)==2 && isequaln(lines.YData,tan(x)))
            for k = 1:2
                pole = (2*k-3)*pi/2;
                assert(x(gaps(k)-1)<pole && x(gaps(k)+1)>pole)
                assert(~any(x(1:end-1)<=pole & x(2:end)>=pole))
            end
        case 9
            assert(isempty(curves) && numel(lines)==3)
            growth = findobj(lines,'LineStyle','-');
            decay = findobj(lines,'LineStyle','--');
            inverse = findobj(lines,'LineStyle','-.');
            x = growth.XData;
            assert(isequal(x,decay.XData) && isequal(growth.YData,2.^x))
            assert(isequal(decay.YData,0.5.^x) && all(inverse.XData>0))
            assert(isequal(inverse.YData,log2(inverse.XData)))
    end
    if ~isempty(folder)
        file = fullfile(folder,sprintf('chart102_%02d.png',n));
        print(created,file,'-dpng','-r120')
        info = imfinfo(file);
        assert(info.Width==1920 && info.Height==1080)
    end
end

function verifyPoints(h,x,y,open)
    assert(isscalar(h) && strcmp(h.LineStyle,'none') && ~strcmp(h.Marker,'none'))
    assert(isequal(h.XData,x) && isequal(h.YData,y))
    assert(isnumeric(h.MarkerFaceColor) && isequal(h.MarkerFaceColor,[1 1 1])==open)
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
