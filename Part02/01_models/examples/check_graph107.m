function logText = check_graph107(folder)
% 逐节和整份运行，复查坐标、曲线、标记、图例和回显。指定新目录时导出六张图。
% SPDX-License-Identifier: Apache-2.0
    arguments
        folder (1,:) char = ''
    end
    if ~isempty(folder)
        assert(~isfile(folder) && ~isfolder(folder),'请指定尚未使用的目录。')
        [ok,msg,id] = mkdir(folder);
        assert(ok && isempty(id),'无法新建导出目录。%s',msg)
    end
    restore = domain901_path(); %#ok<NASGU>
    here = fileparts(mfilename('fullpath'));
    source = fileread(fullfile(here,'graph107.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==7)
    logText = sprintf('第二篇 第 1 章后专题　解题的基本原则\nMATLAB R%s，graph107.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,6);
    for n = 1:6
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:6,''),strjoin(outputs,newline)))
    fprintf('GRAPH107_OK sections=6\n')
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
        assert(isscalar(ax))
        checkAxes(ax,n)
        checkPanel(ax,n)
        if ~isempty(folder)
            file = fullfile(folder,sprintf('graph107_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkAxes(ax,n)
    assert(strcmp(ax.XAxisLocation,'origin') && strcmp(ax.YAxisLocation,'origin'))
    assert(strcmp(ax.XDir,'normal') && strcmp(ax.YDir,'normal'))
    xNames = ["t (s)" "x (cm)" "x" "x (kΩ)" "x" "更新次数"];
    yNames = ["电压 (V)" "y (cm)" "f(x)" "等效阻值 (kΩ)" "y" "电压 (V)"];
    if ismember(n,[2 5])
        assert(isequal(ax.DataAspectRatio,[1 1 1]))
    end
    assert(strcmp(ax.XLabel.String,xNames(n)) && strcmp(ax.YLabel.String,yNames(n)))
    assert(ax.XLabel.Rotation==0 && ax.YLabel.Rotation==0)
    arrowX = findall(ax,'Tag','xArrow');
    arrowY = findall(ax,'Tag','yArrow');
    assert(isscalar(arrowX) && isscalar(arrowY) && isscalar(findall(ax,'Tag','origin')))
    assert(arrowX.XData(end)>ax.XLim(2) && arrowX.YData(end)==0)
    assert(arrowY.YData(end)>ax.YLim(2) && arrowY.XData(end)==0)
end

function checkPanel(ax,n)
    h = flipud(findall(ax,'Type','line'));
    counts = [5 2 5 5 2 4];
    assert(numel(h)==counts(n))
    assert(isempty(ax.Legend)==ismember(n,[2 5]))
    switch n
        case 1
            % 用等价的电压式复算整条曲线，再把交点代入 (1+t)exp(t)=3。
            t = 0:0.005:2;
            v = 12-12./((1+t).*exp(t));
            checkLine(h(1),t,v,'-','none')
            checkLine(h(2),[0 2],[8 8],'--','none')
            checkLine(h(3),0:0.5:2,v(1:100:end),'none','o')
            u = h(4).XData;
            assert(isscalar(u) && u>0.5 && u<1 && abs((1+u)*exp(u)-3)<1e-12)
            checkLine(h(4),u,8,'none','diamond')
            assert(isscalar(findall(ax,'Type','text','String',sprintf('%.6f s',u))))
            checkLine(h(5),1,12-6/exp(1),'none','square')
            assert(find(h(3).YData>8,1)==3)
            checkLegend(ax,h([1 3 2 4 5]),["连续模型" "采样" "门限" "交点" "首超样本"])
        case 2
            checkLine(h(1),[1 9 9 1 1],[1 1 7 7 1],'-','none')
            checkLine(h(2),[1 9],[1 7],'--','none')
            for label = ["8 cm" "6 cm" "10 cm"]
                assert(isscalar(findall(ax,'Type','text','String',label)))
            end
        case 3
            % 分段公式验算平台和两侧，再分查交点与横轴上的开区间。
            x = -0.5:0.01:4.5;
            f = max(2,2*abs(x-2));
            checkLine(h(1),x,f,'-','none')
            checkLine(h(2),[-0.5 4.5],[3 3],'--','none')
            checkLine(h(3),[1 3],[2 2],'none','o')
            checkLine(h(4),[0.5 3.5],[3 3],'none','diamond')
            checkLine(h(5),[0.5 3.5],[0 0],'-','o')
            assert(isequal(h(4).MarkerFaceColor,h(4).Color))
            assert(isequal(h(5).MarkerFaceColor,[1 1 1]))
            assert(isequal(h(1).YData<3,x>0.5 & x<3.5))
            checkLegend(ax,h([1 2 5]),["两距离之和" "水平线 y = 3" "解集"])
        case 4
            x = 0.01:0.01:6;
            styles = {'-','--','-.',':'};
            for j = 1:4
                % 初值和各轮的电导相加，独立检验 600 个输入。
                checkLine(h(j),x,1./(1./x+(j-1)/2),styles{j},'none')
                if j>1
                    assert(all(h(j).YData<h(j-1).YData))
                end
            end
            checkLine(h(5),0,0,'none','o')
            assert(isequal(h(5).MarkerFaceColor,[1 1 1]) && strcmp(h(5).HandleVisibility,'off'))
            checkLegend(ax,h(1:4),["初始" "第 1 轮" "第 2 轮" "第 3 轮"])
        case 5
            box = findall(ax,'Type','patch','Tag','');
            assert(isscalar(box) && isequal(box.XData(:).',[-2 2 2 -2]))
            assert(isequal(box.YData(:).',[-1 -1 1 1]) && box.FaceAlpha>0)
            assert(isnumeric(box.EdgeColor) && strcmp(box.LineStyle,'-'))
            % 按列列举允许点，剩余格点须恰好被叉号覆盖。
            x = repelem(-3:3,5);
            y = repmat(-2:2,1,7);
            keep = abs(x)<=2 & abs(y)<=1;
            checkLine(h(1),x(keep),y(keep),'none','o')
            checkLine(h(2),x(~keep),y(~keep),'none','x')
            assert(isequal(h(1).MarkerFaceColor,h(1).Color))
            assert(nnz(keep)==15 && nnz(keep & (abs(x)==2 | abs(y)==1))==12)
        case 6
            m = 0:6;
            y = 8*(1-2.^(-m));
            checkLine(h(1),[0 6],[7 7],'--','none')
            checkLine(h(2),[0 6],[8 8],':','none')
            checkLine(h(3),m,y,'none','o')
            checkLine(h(4),4,7.5,'none','square')
            assert(y(4)==7 && m(find(y>7,1))==4 && all(y<8))
            assert(isscalar(findall(ax,'Type','text','String','7.875 V')))
            checkLegend(ax,h([3 1 2 4]),["离散电压" "门限 7 V" "上界 8 V" "首次超过"])
    end
end

function checkLegend(ax,h,strings)
    assert(isequal(string(ax.Legend.String(:).'),strings))
    assert(isequal(string({h.DisplayName}),strings))
end

function checkLine(h,x,y,style,marker)
    assert(isequal(h.XData,x) && isequal(size(h.YData),size(y)))
    assert(all(abs(h.YData-y)<1e-12))
    assert(strcmp(h.LineStyle,style) && strcmp(h.Marker,marker))
end

function checkOutput(out,n)
    switch n
        case 1
            expected = sprintf('2  0.5  %.6f  0\n3  1.0  %.6f  1\n0.617642  8.000000', ...
                12-8/sqrt(exp(1)),12-6/exp(1));
        case 2
            expected = '8  6  10  28  48';
        case 3
            expected = sprintf('0.5  3  0\n1.0  2  1\n3.0  2  1\n3.5  3  0');
        case 4
            expected = sprintf('%d  %.6f\n',[0:3;6 3/2 6/7 3/5]);
            expected(end) = [];
        case 5
            expected = '5  7  15  20';
        case 6
            expected = sprintf('%d  %.3f  %d\n',[0:6;0 4 6 7 7.5 7.75 7.875;0 0 0 0 1 1 1]);
            expected(end) = [];
    end
    assert(strcmp(out,expected))
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
