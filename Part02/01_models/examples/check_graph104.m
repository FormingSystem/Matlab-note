function logText = check_graph104(folder)
% 验证各节的对象和回显，再整份运行。指定新目录时另存八张结果图。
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
    source = fileread(fullfile(here,'graph104.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==9)
    logText = sprintf('第二篇 1.4　指数函数\nMATLAB R%s，graph104.m 分节实测\n', ...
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
    fprintf('GRAPH104_OK sections=8\n')
end

function out = replay(source,n,folder)
    entry = findall(groot,'Type','figure');
    previous = get(groot,'DefaultFigureVisible');
    restore = onCleanup(@() finish(entry,previous)); %#ok<NASGU>
    set(groot,'DefaultFigureVisible','off')
    out = run_record_block(source);
    created = setdiff(findall(groot,'Type','figure'),entry);
    if n==0
        assert(numel(created)==8)
        return
    end
    assert(isscalar(created))
    axesList = findall(created,'Type','axes');
    assert(numel(axesList)==1+(n==3))
    for ax = axesList(:).'
        assert(ax.XLabel.Rotation==0 && ax.YLabel.Rotation==0)
        if n~=8
            assert(strcmp(ax.XAxisLocation,'origin') && strcmp(ax.YAxisLocation,'origin'))
            arrowX = findall(ax,'Tag','xArrow');
            arrowY = findall(ax,'Tag','yArrow');
            assert(isscalar(arrowX) && isscalar(arrowY) && isscalar(findall(ax,'Tag','origin')))
            assert(max(arrowX.XData)>ax.XLim(2) && max(arrowY.YData)>ax.YLim(2))
        end
    end
    if n==3
        checkWindows(axesList)
    else
        lines = findall(axesList,'Type','line');
        counts = [3 3 0 7 5 5 3 3];
        assert(numel(lines)==counts(n))
        solid = findobj(lines,'LineStyle','-');
        dashed = findobj(lines,'LineStyle','--');
        dotDash = findobj(lines,'LineStyle','-.');
        points = findobj(lines,'Marker','o');
        diamond = findobj(lines,'Marker','diamond');
        switch n
            case 1
                x = -3:0.01:3;
                checkLine(solid,x,1./2.^x)
                checkLine(dashed,x,ones(size(x)))
                checkLine(dotDash,x,2.^x)
                assert(isequal([solid.YData(x==0) dashed.YData(x==0) dotDash.YData(x==0)],[1 1 1]))
            case 2
                x = -3:0.01:3;
                checkLine(solid,x,4-2.^x)
                checkLine(dashed,[-3 3],[4 4])
                checkLine(points,[0 2],[3 0])
                assert(all(solid.YData<4))
            case 4
                lengths = arrayfun(@(h) numel(h.XData),solid);
                t = 0:0.005:2;
                checkLine(solid(lengths>2),t,5*4.^t)
                steps = solid(lengths==2);
                assert(numel(steps)==4)
                q = 0:0.5:2;
                y = [5 10 20 40 80];
                for j = 1:4
                    s = steps(arrayfun(@(h) h.XData(1)==q(j),steps));
                    checkLine(s,q(j:j+1),[y(j) y(j)])
                end
                white = findobj(points,'MarkerFaceColor',[1 1 1]);
                filled = setdiff(points,white);
                checkLine(white,q(2:5),y(1:4))
                checkLine(filled,q,y)
                assert(isnumeric(filled.MarkerFaceColor))
            case 5
                t = 0:3;
                y = [5 9 21 39];
                checkLine(points(arrayfun(@(h) numel(h.XData)>1,points)),t,y)
                checkLine(diamond,4,76)
                % 独立逐底求最小二乘，不把第 4 秒的数据放入拟合。
                candidates = (100:250)/100;
                loss = zeros(size(candidates));
                for j = 1:numel(candidates)
                    w = candidates(j).^t;
                    a = w.'\y.';
                    loss(j) = norm(a*w-y)^2;
                end
                [~,k] = min(loss);
                b = candidates(k);
                assert(b==1.98 && sum(loss==min(loss))==1)
                a = (b.^t).'\y.';
                u = 0:0.01:3;
                v = 3:0.01:4;
                checkLine(solid,u,a*b.^u)
                checkLine(dashed,v,a*b.^v)
                checkLine(points(arrayfun(@(h) isscalar(h.XData),points)),4,a*b^4)
                assert(dashed.YData(end)>diamond.YData)
            case 6
                u = 1:0.01:5;
                v = 0:0.01:1;
                checkLine(solid,u,4*2.^(1-u))
                checkLine(dashed,v,4*2.^(1-v))
                checkLine(points,[1 2 4 5],[4 2 0.5 0.25])
                checkLine(findobj(lines,'Marker','square'),0,8)
                checkLine(diamond,3,1)
            case 7
                x = -2:0.01:2;
                checkLine(solid,x,exp(x))
                checkLine(dashed,x,2.^x)
                checkLine(dotDash,x,3.^x)
                assert(all(solid.YData(x<0)<dashed.YData(x<0)))
                assert(all(solid.YData(x>0)>dashed.YData(x>0)))
            case 8
                x = 6.7:0.001:7.1;
                q = (67:71)/10;
                checkLine(solid,x,exp(x))
                checkLine(dashed,[6.7 7.1],[1000 1000])
                checkLine(points,q,exp(q))
                assert(isequal(ax.XTick,q) && ax.XLim(1)>0 && ax.YLim(1)>0)
                assert(isequal(find(points.YData>1000),[4 5]))
        end
    end
    if ~isempty(folder)
        file = fullfile(folder,sprintf('graph104_%02d.png',n));
        print(created,file,'-dpng','-r120')
        info = imfinfo(file);
        assert(info.Width==1920 && info.Height==1080)
    end
end

function checkWindows(axesList)
    [~,index] = sort(arrayfun(@(ax) ax.Position(1),axesList));
    right = [5 8];
    for j = 1:2
        ax = axesList(index(j));
        lines = findall(ax,'Type','line');
        x = -2:0.01:right(j);
        checkLine(findobj(lines,'LineStyle','-'),x,2.^x)
        checkLine(findobj(lines,'LineStyle','--'),x,x.^2)
        assert(ax.XLim(2)>right(j) && ax.YLim(2)>2^right(j))
        points = findall(ax,'Type','line','Marker','o');
        if j==1
            assert(isscalar(points) && numel(points.XData)==3)
            u = points.XData;
            assert(u(1)>-1 && u(1)<0 && isequal(u(2:3),[2 4]))
            checkLine(points,u,u.^2)
            checkLine(points,u,2.^u)
        else
            assert(isempty(points))
        end
    end
end

function checkLine(h,x,y)
    assert(isscalar(h) && isequal(h.XData,x) && isequal(size(h.YData),size(y)))
    assert(all(abs(h.YData-y)<1e-12))
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
