function logText = check_view101(folder)
% 验证各节的对象和回显，再整份运行。指定新目录时另存六张结果图。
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
    source = fileread(fullfile(here,'view101.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==7)
    logText = sprintf('第二篇 1.1　表示函数的四种方法\nMATLAB R%s，view101.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,6);
    for j = 1:6
        lines = splitlines(strtrim(parts{j+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',j)))
        outputs{j} = replay(strjoin(lines(2:end),newline),j,folder);
        logText = [logText newline lines{1} newline outputs{j} newline]; %#ok<AGROW>
    end
    allOutputs = replay(source,0,'');
    compact = @(s) regexprep(strtrim(s),'\s+',' ');
    assert(strcmp(compact(allOutputs),compact(strjoin(outputs,newline))))
    fprintf('VIEW101_OK sections=6\n')
end

function out = replay(source,n,folder)
    entry = findall(groot,'Type','figure');
    previous = get(groot,'DefaultFigureVisible');
    restore = onCleanup(@() finish(entry,previous)); %#ok<NASGU>
    set(groot,'DefaultFigureVisible','off')
    out = run_record_block(source);
    created = setdiff(findall(groot,'Type','figure'),entry);
    if n==0
        assert(numel(created)==6)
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
        case 1
            assert(isempty(curves) && isscalar(lines))
            verifyPoints(lines,[0 1 2],[1 2 5],false)
        case 2
            assert(isscalar(curves) && numel(lines)==4 && isequal(curves.XRange,[0 2]))
            dots = findobj(lines,'Marker','o');
            samples = dots(arrayfun(@(p) numel(p.XData)==3,dots));
            estimate = dots(arrayfun(@(p) isscalar(p.XData),dots));
            verifyPoints(samples,[0 1 2],[1 2 5],false)
            verifyPoints(estimate,0.5,1.25,false)
            verifyPoints(findobj(lines,'Marker','diamond'),0.5,1.5,false)
            chord = findobj(lines,'LineStyle','--');
            assert(isequal(chord.XData,samples.XData) && isequal(chord.YData,samples.YData))
            assert(isequal(curves.Function(samples.XData),samples.YData))
            assert(interp1(chord.XData,chord.YData,0.5)==1.5 && curves.Function(0.5)==1.25)
        case 3
            assert(isequal(ax.DataAspectRatio,[1 1 1]) && numel(curves)==2 && numel(lines)==2)
            probe = findobj(lines,'LineStyle','--');
            assert(isequal(probe.XData,[0.6 0.6]) && min(probe.YData)<-1 && max(probe.YData)>1)
            verifyPoints(findobj(lines,'Marker','o'),[0.6 0.6],[0.8 -0.8],false)
            assert(isequal(sort(arrayfun(@(h) h.Function(0.6),curves(:))),[-0.8;0.8]))
            for j = 1:2
                assert(isequal(curves(j).XRange,[-1 1]) && all(curves(j).Function([-1 1])==0))
            end
        case 4
            assert(isempty(curves) && isscalar(lines) && strcmp(lines.LineStyle,'-'))
            assert(isequal(lines.XData,-2:2) && isequal(lines.YData,[2 1 0 1 2]))
        case {5,6}
            assert(isempty(curves))
            segments = findobj(lines,'LineStyle','-');
            dots = findobj(lines,'Marker','o');
            assert(numel(dots)==2 && numel(lines)==numel(segments)+2)
            holes = findobj(dots,'MarkerFaceColor',[1 1 1]);
            solid = setdiff(dots,holes);
            if n==5
                assert(numel(segments)==3)
                for k = 0:2
                    verifySegment(segments,[k k+1],[k k])
                end
                verifyPoints(solid,[0 1 2],[0 1 2],false)
                verifyPoints(holes,[1 2 3],[0 1 2],true)
            else
                assert(numel(segments)==2)
                verifySegment(segments,[-2 0],[2 0])
                verifySegment(segments,[0 2],[1 1])
                verifyPoints(solid,[-2 0 2],[2 1 1],false)
                verifyPoints(holes,0,0,true)
            end
    end
    if ~isempty(folder)
        file = fullfile(folder,sprintf('view101_%02d.png',n));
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

function verifySegment(segments,x,y)
    assert(nnz(arrayfun(@(h) isequal(h.XData,x) && isequal(h.YData,y),segments))==1)
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
