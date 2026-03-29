clear;
clc
load solar % load the example
mm=50;
N=960;
Dataset.training=xx(1:16696,1:4);% Training data.
Dataset.traininglabels=xx(1:16696,5);% Ground truth.
Dataset.testing=xx(16697:end,1:4); % Testing data.
[zb rg]=wmdeepzb(mm,Dataset.training,Dataset.traininglabels);
yy=wmdeepyy(mm,zb,rg,Dataset.testing);
y=xx(16697:end,5);
for i=1:N
e(i)=y(i)-yy(i);
end;
figure(1)
plot(e); % Plot the DCFS error curve in Fig. 12.
rmse=sqrt(mean((yy-(y')).^2))
plot(yy)
hold on
plot(y)
