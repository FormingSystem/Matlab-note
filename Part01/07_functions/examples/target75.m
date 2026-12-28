gain = 2;
target = 18;
model = @(u,k) k.*u.^2;
g = @(u) model(u,gain)-target;
