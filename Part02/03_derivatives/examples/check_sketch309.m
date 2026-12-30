function check_sketch309(folder)
% 检查 3.9 十张示意图的文字边界、数据比例与运动方向。给出全新目录时另存 PNG。
% SPDX-License-Identifier: Apache-2.0
    arguments
        folder (1,:) char = ''
    end
    if ~isempty(folder)
        assert(~isfile(folder) && ~isfolder(folder),'请指定尚未使用的目录。')
        [ok,msg,id] = mkdir(folder);
        assert(ok && isempty(id),'无法新建导出目录。%s',msg)
    end
    previous = get(groot,'DefaultFigureVisible');
    restore = onCleanup(@() set(groot,'DefaultFigureVisible',previous));
    set(groot,'DefaultFigureVisible','off')
    for n=1:10
        inspect(n,folder)
    end
    fprintf('SKETCH309_OK figures=10\n')
end

function inspect(n,folder)
    fig = sketch309(n);
    closeIt = onCleanup(@() delete(fig));
    drawnow
    ax = findall(fig,'Type','axes');
    assert(isscalar(ax) && isequal(ax.DataAspectRatio,[1 1 1]))
    labels = findall(ax,'Tag','caption');
    rect = vertcat(labels.Extent);
    edge = rect(:,1:2)+rect(:,3:4);
    assert(all(rect(:,1:2)>0,'all') && all(edge<[16 9],'all'))
    assert(all([labels.FontSize]>=19))
    for i=1:numel(labels)-1
        overlaps = min(edge(i,:),edge(i+1:end,:))-max(rect(i,1:2),rect(i+1:end,1:2));
        assert(~any(all(overlaps>0,2)),'图 %d 的文字与其他标记重叠。',n)
    end
    checkLines(ax,n)
    if ~isempty(folder)
        file = fullfile(folder,sprintf('sketch309_%02d.png',n));
        print(fig,file,'-dpng','-r120')
        info = imfinfo(file);
        assert(info.Width==1920 && info.Height==1080)
    end
end

function checkLines(ax,n)
    p = points(ax,'model');
    arrows = flip(findall(ax,'Tag','arrow'));
    direction = sign([diff(vertcat(arrows.XData),1,2), diff(vertcat(arrows.YData),1,2)]);
    switch n
        case 1
            delta = diff(p)/0.62;
            near(delta,[6 -8])
            near(norm(delta),10)
            near(direction,[0 -1;1 0])
        case 2
            sides = (p([1 3],:)-p(2,:))/0.85;
            near(sides,[-3 6;3 6])
            near((points(ax,'water')-p(2,:))/0.85,[-1 2;1 2])
            near((points(ax,'radius')-p(2,:))/0.85,[0 2;1 2])
            near(direction,[0 1])
        case 3
            origin = [arrows(2).XData(1) arrows(1).YData(1)];
            near((p-origin)/1.14,[3 0;0 -4])
            near(direction,[1 0;0 1;-1 0;0 1])
        case 4
            near((p-p(2,:))/1.14,[0 4;0 0;3 4])
            turn = points(ax,'turn')-p(2,:);
            angles = atan2(turn(:,1),turn(:,2));
            assert(all(diff(angles)>0))
            near(angles([1 end]),[0;atan(3/4)])
            near(direction,[1 0])
        case 5
            near(diff(p)/1.42,[4 3])
            near(direction,[1 0])
        case 6
            d = points(ax,'diameter');
            r = points(ax,'radius');
            near(r(1,:),mean(d))
            near(2*norm(diff(r)),norm(diff(d)))
            near(vecnorm(p-r(1,:),2,2),norm(diff(r)))
            near(direction,[1 0;-1 0])
        case 7
            near(diff(points(ax,'lamp'))/0.92,[0 4.8])
            near(diff(points(ax,'board'))/0.92,[0 1.2])
            near(diff(p)/0.92,[6 -3.6;2 -1.2])
            near(direction,[1 0])
        case 8
            near(diff(p)/0.11,[60-18*2 16*2])
            near(direction,[1 0;0 1])
        case 9
            O = p(3,:)-[2 0]*0.56;
            near((p-O)/0.56,[0 3;0 2;2 0;6 0;12 2;13 2;13 3])
            near((points(ax,'water')-O)/0.56,[1 1;9 1])
            near(direction,[0 -1])
        case 10
            h = points(ax,'height');
            near((p-h(2,:))/0.04,[-50 0;0 120;90 0])
            near(sum(vecnorm(diff(p),2,2))/0.04,280)
            near(direction,[-1 0;-1 0])
    end
end

function xy = points(ax,tag)
    g = findall(ax,'Tag',tag);
    assert(isscalar(g))
    xy = [g.XData(:) g.YData(:)];
end

function near(actual,expected)
    assert(all(abs(actual-expected)<1e-10,'all'))
end
