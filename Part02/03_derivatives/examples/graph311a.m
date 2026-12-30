%% 【01】 H26　三个倒数函数
x = linspace(-3,3,1201);
x(601) = 0;
k = x~=0;
p = NaN(size(x));
q = p;
p(k) = csch(x(k));
q(k) = coth(x(k));
ax = axes(figure);
plot(ax,x,p,'-',x,sech(x),'--',x,q,'-.','LineWidth',4)
colororder(ax,{'#185A9D','#B63A10','#00725D'})
style301(ax,'取倒数后，原来的零点在哪里','x','y', ...
    [-3.2 3.2],[-4 4],-3:0.5:3,-4:4)
legend(ax,{'csch x','sech x','coth x'},'Location','northwest','FontSize',19)
fprintf('x = 0: %g %g %g\n',p(601),sech(x(601)),q(601))

%% 【02】 H32　三个反双曲函数
x = (-3000:3000)/1000;
p = NaN(size(x));
q = p;
r = p;
k = x~=0;
p(k) = acsch(x(k));
k = x>0 & x<=1;
q(k) = asech(x(k));
k = abs(x)>1;
r(k) = acoth(x(k));
ax = axes(figure);
plot(ax,x,p,'--',x,q,'-',x,r,'-.','LineWidth',4)
hold(ax,'on')
plot(ax,1,0,'ko','MarkerFaceColor','#FFBE33','MarkerSize',13,'LineWidth',2)
colororder(ax,{'#185A9D','#B63A10','#00725D'})
style301(ax,'反函数的三组实数输入范围','x','y', ...
    [-3.2 3.2],[-3.5 3.5],-3:0.5:3,-3:3)
legend(ax,{'acsch x','asech x','acoth x'},'Location','northwest','FontSize',19)
fprintf('x = 1: %.4f %g %g\n',p(4001),q(4001),r(4001))
