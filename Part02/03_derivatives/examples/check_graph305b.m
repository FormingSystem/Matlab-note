function logText = check_graph305b(folder)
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
    source = fileread(fullfile(here,'graph305b.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==12)
    logText = sprintf('第二篇 3.5　隐函数求导法　练习绘图\nMATLAB R%s，graph305b.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,11);
    for n = 1:11
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:11,''),strjoin(outputs,newline)))
    fprintf('GRAPH305B_OK sections=11\n')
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
            file = fullfile(folder,sprintf('graph305b_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        'I37 y(1) = 1 slope = 1'
        'I38 y(3) = -3 slope = 0.5 horizontal at x = 2.666667, y = +/-3.079201'
        'I45 k = 0 horizontal points = 8 I45 k = 3 horizontal points = 6'
        'I46 horizontal points = 8 at x = 1: y = +/-1.000000, +/-1.732051'
        'I53 P = (2.414214, 1.414214) dot(U,V) = 0'
        'I54 P = (2.000000, 1.000000) dot(U,V) = 0'
        'I55 P = (2.000000, 1.000000) dot(U,V) = 0'
        'I56 P = (1.000000, 1.000000) dot(U,V) = 0'
        'I60 min on grid = 1 isempty(C0) = 1 isempty(C2) = 0'
        'I62 Q = (1.838710, -1.193548)'
        'I67 slope = 0.666667 T = (-3.200000, 1.200000) h = 4'
    };
    assert(strcmp(regexprep(strtrim(out),'\s+',' '),expected{n}))
end

function verifyPanels(fig,ax,n)
    assert(numel(ax)==1+ismember(n,[3 5:8]))
    [~,order] = sort(arrayfun(@(a) a.Position(1),ax));
    ax = ax(order);
    p = flipud(findobj(ax(1),'Type','line'));
    x = p(1).XData;
    y = p(1).YData;
    switch n
        case 1
            assert(max(abs(y.^2-x.^4.*(2-x.^2)))<1e-12 && all(y>=0))
            assert(isequal(p(2).XData,x) && isequal(p(2).YData,-y))
            assert(all(y(abs(x)==1)==1) && all(y([1 end])==0))
            assert(max(abs(p(3).XData-p(3).YData))<1e-12)
            assert(isequal(p(4).XData,[-1 1]) && isequal(p(4).YData,[-1 1]))
        case 2
            assert(max(abs(y.^2-x.^2.*(4-x)))<1e-12 && y(x==0)==0 && y(x==3)==3)
            assert(isequal(p(2).XData,x) && isequal(p(2).YData,-y))
            assert(max(abs(2*p(3).YData-p(3).XData+9))<1e-12)
            assert(all(p(6).XData==8/3) && p(7).XData==3 && p(7).YData==-3)
            assert(max(abs(p(6).YData-[1 -1]*16/(3*sqrt(3))))<1e-12)
            assert(all(p(4).YData==p(6).YData(1)) && all(p(5).YData==p(6).YData(2)))
        case 3
            for j = 1:2
                c = 3*(j-1);
                F = @(u,v) v.^4-5*v.^2+4-u.^3+3*u-c;
                checkContour(ax(j),F,0,4e-4)
                q = flipud(findobj(ax(j),'Type','line'));
                u = q(1).XData;
                v = q(1).YData;
                assert(numel(u)==8-2*(j-1) && all(u.^2==1) && all(4*v.^3-10*v~=0))
                assert(size(unique([u;v].','rows'),1)==numel(v) && max(abs(F(u,v)))<1e-12)
            end
            assert(isequal(p(4).XData,[0 0]) && isequal(p(4).YData,[1 2]))
            assert(all(p(2).YData==1+p(2).XData/2) && all(p(3).YData==2-p(3).XData/4))
        case 4
            for j = 1:5
                u = p(j).XData;
                v = p(j).YData;
                assert(max(abs(v.^2.*(4-v.^2)-3*u.^2.*(u-2).^2))<1e-12)
            end
            assert(isequal(p(2).YData,-y) && isequal(p(4).YData,-p(3).YData))
            assert(all(p(3).YData(x==0 | x==2)==0))
            assert(isequal(p(5).XData,[0 1 1 2 0 1 1 2]))
            assert(max(abs(p(5).YData.^2-[4 1 3 4 4 1 3 4]))<1e-12)
            assert(isequal(p(6).XData,[0 2]) && all(p(6).YData==0))
        case {5,6,7,8}
            verifyFamily(ax,p,n)
        case 9
            F = @(x,y) (x-2+y/2).^2+3*y.^2/4+1;
            checkContour(ax,F,2,3e-5)
            assert(isscalar(x) && x==2 && y==0 && F(x,y)==1)
        case 10
            F = @(x,y) x.^2-x.*y+y.^2-7;
            assert(max(abs(F(x,y)))<1e-12)
            assert(max(abs(F(p(4).XData,p(4).YData)))<1e-12)
            assert(isequal([p(4).XData(1) p(4).YData(1)],[1 3]))
            assert(max(abs(31*[p(4).XData(2) p(4).YData(2)]-[57 -37]))<1e-12)
            assert(max(abs(5*p(2).XData+p(2).YData-8))<1e-12)
            assert(max(abs(5*p(3).YData-p(3).XData-14))<1e-12)
            assert(isscalar(findobj(fig,'Type','legend')))
        case 11
            ellipse = findobj(ax,'Type','patch');
            assert(isscalar(ellipse))
            assert(max(abs(ellipse.XData.^2+4*ellipse.YData.^2-16))<1e-12)
            assert(all(x==1) && max(abs(y-[0 4]))<1e-12)
            assert(p(4).XData==1 && abs(p(4).YData-4)<1e-12)
            assert(isequal(p(2).XData,[-5 1]) && max(abs(p(2).YData-[0 4]))<1e-12)
            assert(p(3).XData(1)==-5 && p(3).YData(1)==0)
            u = p(3).XData(2);
            v = p(3).YData(2);
            assert(abs(u^2+4*v^2-16)<1e-12 && u<0 && v>0)
            % 接触点处的切线 u*x+4*v*y=16 同时经过 A 和光源。
            assert(max(abs(u*p(2).XData+4*v*p(2).YData-16))<1e-12)
    end
end

function verifyFamily(ax,p,n)
    assert(numel(p)==5 && all([ax.DataAspectRatio]==1))
    for k = 1:4
        x = p(k).XData;
        y = p(k).YData;
        u = x-1;
        switch n
            case 5
                if k<=2
                    residual = u.^2+y.^2-k^2;
                elseif k==3
                    residual = y-u;
                else
                    residual = u;
                end
                P = [1+sqrt(2) sqrt(2)];
                normals = [1 1; -1 1];
            case 6
                if k<=2
                    residual = u.^2+y.^2-2*k*u;
                else
                    residual = u.^2+y.^2-2*(k-2)*y;
                end
                P = [2 1];
                normals = [0 1; 1 0];
            case 7
                if k<=2
                    residual = y-(-1)^(k+1)*u.^2;
                else
                    residual = u.^2+2*y.^2-3*(k-2);
                end
                P = [2 1];
                normals = [-2 1; 1 2];
            case 8
                if k<=2
                    residual = y-(-1)^(k+1)*x.^4;
                else
                    residual = x.^2+4*y.^2-5*(k-2);
                end
                P = [1 1];
                normals = [-4 1; 1 4];
        end
        assert(max(abs(residual))<1e-12)
    end
    q = flipud(findobj(ax(2),'Type','line'));
    assert(isequal([p(5).XData p(5).YData],P) && isequal([q(4).XData q(4).YData],P))
    % 两条切线都须过 P 并且与对应曲线的梯度垂直，两线还须互相垂直。
    D = zeros(2);
    for k = 1:2
        offsets = [q(k).XData(:) q(k).YData(:)]-P;
        assert(max(abs(offsets*normals(k,:).'))<1e-12)
        assert(max(abs(sum(offsets,1)))<1e-12)
        D(k,:) = diff(offsets);
        assert(norm(D(k,:))>1)
    end
    assert(abs(dot(D(1,:),D(2,:)))<1e-12)
    corner = [q(3).XData(:) q(3).YData(:)]-P;
    assert(max(abs(corner(1,:)+corner(3,:)-corner(2,:)))<1e-12)
    assert(abs(dot(corner(1,:),corner(3,:)))<1e-12)
end

function checkContour(ax,F,level,tol)
    % 检查实际等值线的顶点。网格内插造成的残差按本图网格间距另验。
    curve = findobj(ax,'Type','contour');
    assert(isscalar(curve))
    C = curve.ContourMatrix;
    assert(~isempty(C))
    j = 1;
    while j<size(C,2)
        assert(C(1,j)==level)
        k = j+C(2,j);
        assert(max(abs(F(C(1,j+1:k),C(2,j+1:k))-level))<tol)
        j = k+1;
    end
    assert(j==size(C,2)+1)
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
