fs = 400;                %采样频率
t = 0:1/fs:1.5;          %时间轴
x = sin(2*pi*4*t);       %低频正弦信号
y = 0.4*sin(2*pi*120*t); %高频正弦信号
N=100;
for i = 1:length(t)       %将高频信号处理成间断性
    if mod(t(i),0.25)>0.11&&mod(t(i),0.25)<0.12
    else
        y(i)=0;
    end
end
sig = x+y;                %信号叠加
figure('color','white')
plot(t,sig,'k')           %绘制混合信号
xlabel('时间')

xlabel('时间')
ylabel('辐值')

allmode = eemd(sig',0.01,100); %EEMD模态分解 sig叠加信号  0.01信号的标准差的倍数，
figure                         %  一般取0.01-0.5       100 表示执行eemd总次数
subplot(6,2,1);
plot(t,allmode(:,1));
ylabel('原信号');
subplot(6,2,2);
P2 = abs(fft(allmode(:,1))/N);
P1 = P2(1:N/2+1);
plot(f,P1,'k');

subplot(6,2,3)
plot(t,allmode(:,2));
ylabel('IMF1')
subplot(6,2,4);
P2 = abs(fft(allmode(:,2))/N);
P1 = P2(1:N/2+1);
plot(f,P1,'k');
subplot(6,2,5);
plot(t,allmode(:,3));
ylabel('IMF2')
subplot(6,2,6);
P2 = abs(fft(allmode(:,3))/N);
P1 = P2(1:N/2+1);
plot(f,P1,'k');
subplot(6,2,7);
plot(t,allmode(:,4));
ylabel('IMF3')
subplot(6,2,8);
P2 = abs(fft(allmode(:,4))/N);
P1 = P2(1:N/2+1);
plot(f,P1,'k');
subplot(6,2,9);
plot(t,allmode(:,5));
ylabel('IMF4')
subplot(6,2,10);
P2 = abs(fft(allmode(:,5))/N);
P1 = P2(1:N/2+1);
plot(f,P1,'k');
subplot(6,2,11);
plot(t,allmode(:,6));
ylabel('IMF5')
xlabel('t(s)')
subplot(6,2,12);

P2 = abs(fft(allmode(:,6))/N);
P1 = P2(1:N/2+1);
plot(f,P1,'k');
xlabel('f(Hz)')









