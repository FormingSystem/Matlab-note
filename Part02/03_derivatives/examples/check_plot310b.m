function check_plot310b(folder)
% 将图面坐标反算为题中坐标，核对有向线段、函数值和相对次序。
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
    for n=1:5
        inspect(n,folder)
    end
    fprintf('PLOT310B_OK figures=5\n')
end

function inspect(n,folder)
    fig = plot310b(n);
    closeIt = onCleanup(@() delete(fig));
    drawnow
    ax = findall(fig,'Type','axes');
    labels = findall(ax,'Tag','caption');
    rect = vertcat(labels.Extent);
    edge = rect(:,1:2)+rect(:,3:4);
    assert(all(rect(:,1:2)>0,'all') && all(edge<[16 9],'all'))
    assert(all([labels.FontSize]>=19))
    for i=1:numel(labels)-1
        overlap = min(edge(i,:),edge(i+1:end,:))-max(rect(i,1:2),rect(i+1:end,1:2));
        assert(~any(all(overlap>0,2)),'图 %d 中 %s 边界重叠。',n,labels(i).String)
    end
    xp = findobj(ax,'Tag','x-axis');
    yp = findobj(ax,'Tag','y-axis');
    assert(diff(xp.XData)>0 && diff(yp.YData)>0)
    if n<=4
        steps = [1/2 -1/2 -3/8 1/2];
        actual = [-1/4 3/8 -1/2 sqrt(exp(1))-1];
        linear = [-1/2 1 -3/8 1/2];
        dx = findobj(ax,'Tag','dx');
        near((dx.XData-1.05)/3.7,[1 1+steps(n)])
        near(diff(dx.YData),0)
        checkHeight(ax,'change','curve',steps(n),actual(n))
        checkHeight(ax,'dy','tangent',steps(n),linear(n))
    else
        names = {'f','g','h','L'};
        u = [-1/6 0 1/3];
        expected = [(5/6)^3 1 (4/3)^3;1/sqrt(exp(1)) 1 exp(1); ...
                    1-log(2) 1 1+log(2);0.5 1 2];
        for j = 1:4
            p = findobj(ax,'Tag',names{j});
            for k=1:3
                y = p.YData(abs((p.XData-4.32)/14-u(k))<1e-12);
                assert(~isempty(y))
                near((y-1)/1.7,expected(j,k))
            end
        end
    end
    if ~isempty(folder)
        file = fullfile(folder,sprintf('plot310b_%02d.png',n));
        print(fig,file,'-dpng','-r120')
        info = imfinfo(file);
        assert(info.Width==1920 && info.Height==1080)
    end
end

function checkHeight(ax,arrow,trace,dx,dy)
    tip = findobj(ax,'Tag',arrow);
    near(diff(tip.XData),0)
    near((tip.YData-1)/1.7,[2 2+dy])
    p = findobj(ax,'Tag',trace);
    base = p.YData(abs((p.XData-1.05)/3.7-1)<1e-12);
    target = p.YData(abs((p.XData-1.05)/3.7-(1+dx))<1e-12);
    assert(~isempty(base) && ~isempty(target))
    near((base-1)/1.7,2)
    near((target-1)/1.7,2+dy)
end

function near(x,y)
    assert(all(abs(x-y)<1e-11,'all'))
end
