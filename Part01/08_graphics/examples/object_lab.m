function fig = object_lab(number,visibility)
% 输入 object_lab 或 object_lab(4)，选择清单，再单击“运行本例”。
% 右栏按普通图窗的对象和数据重绘。关闭本窗不影响其他图窗。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive,mustBeLessThanOrEqual(number,10)} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    notes = {
        '回显的三列依次是时间、第一路电流和第二路电流。图中只取第一路，2 ms 对应 6 mA。'
        '前两个 1 分别确认 h 属于 ax、ax 属于 f。后面三行是曲线上三个点的横、纵坐标。'
        'y 的第二项已经改为 9，曲线上的第二个点仍为 6 mA。通过 k 把同一条线的线宽改为 3 磅。'
        '第一行确认当前图窗和坐标轴是 f2 和 ax2。省略目标轴时，曲线落在下图的 ax2 中。'
        '画图前的当前轴仍是 ax2。这次把 ax 写在第一个参数的位置，曲线就画在上图。'
        '第二次画图后，ax 仍在。旧曲线 h 已失效，新曲线 h2 在 2 ms 处的读数为 1 mA。'
        '每行依次检查 f、ax 和 h。清轴后只有 h 失效，关窗后三个句柄都失效了。'
        '第一次查询得到 1，说明 f 还没有当前轴。调用 gca 后再查得到 0，此时 ax 已经属于 f。'
        '这次 ax 恰好是当前轴，回显为 1。对照【04】，同一句 plot 也会把相同的数据画到 ax2 里。'
        '第 2 列给出第二路电压。中间的点在 1 ms 处，电压为 1 V。最后一个 1 确认 h 属于 ax。'
    };
    fig = graphics_frame(number,visibility,'8.1　图形对象','objects81.m', ...
        @object_case,@drawObjects,notes);
end

function state = drawObjects(view,n,panels,response)
    if isempty(panels)
        showHistory(response)
    else
        for index = 1:numel(panels)
            showPanel(panels(index),index,numel(panels),n)
        end
    end
    state = '已运行';

    function showPanel(data,j,count,n)
        names = {'f  /  ax','f2  /  ax2'};
        top = 642;
        height = 405;
        gap = 32;
        if count==2
            top = 650 - 290*(j-1);
            height = 135;
            gap = 19;
        end
        if isempty(data.x)
            caption = '空坐标轴';
        else
            caption = sprintf('重绘　原线宽 %g 磅',data.width);
        end
        view.titleBox([982 top 557 49],[names{j} '　' caption])
        a = axes(view.graph,'Units','pixels','Position',view.box([134 top-height-gap-107 411 height]));
        if ~isempty(data.x)
            % 缩印时放大标记、加粗过细的连线。题头保留原始线宽。
            plot(a,data.x,data.y,'-o','LineWidth',max(1.75,data.width), ...
                'MarkerSize',12*view.scale,'Color','#005890','MarkerFaceColor','#005890');
            xticks(a,unique(data.x))
            yticks(a,unique(data.y))
            xlim(a,[min(data.x)-0.4 max(data.x)+0.4])
            ylim(a,[min(data.y)-1 max(data.y)+1])
            xlabel(a,'时间 (ms)')
            if n==10
                ylabel(a,'电压 (V)')
            else
                ylabel(a,'电流 (mA)')
            end
            grid(a,'on')
        else
            xticks(a,[0 0.5 1])
            yticks(a,[0 0.5 1])
        end
        % plot 会重置坐标轴的显示属性，重绘后统一设置字号和标记。
        a.FontUnits = 'pixels';
        a.FontName = view.ui;
        a.FontSize = 25*view.scale;
        a.LineWidth = 1.2;
        a.Box = 'on';
        a.Toolbar.Visible = 'off';
        a.Tag = 'result';
        a.UserData = j;
    end
    function showHistory(response)
        % 每条 disp 依次给出 f、ax、h 的有效性，按执行先后自上而下排。
        valid = reshape(sscanf(response,'%d'),3,3).';
        steps = {'画线后','清轴后','关窗后'};
        names = {'f','ax','h'};
        states = {'失效','有效'};
        view.titleBox([982 634 557 57],'句柄是否仍指向有效对象')
        for j = 1:3
            view.titleBox([1160+(j-1)*130 533 116 60],names{j})
        end
        for row = 1:3
            y = 533 - row*100;
            view.titleBox([982 y 155 69],steps{row})
            for j = 1:3
                h = view.label([1160+(j-1)*130 y 116 69],states{valid(row,j)+1},28,view.navy,view.white);
                h.HorizontalAlignment = 'center';
                h.Tag = 'result';
            end
        end
        view.titleBox([982 139 557 57],'最终状态　清单创建的图窗已关闭')
    end
end
