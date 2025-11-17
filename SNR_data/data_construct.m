% The following 13 lines generate data file xx for Example 1 (predict
% the Mackey-Glass time-series plus noise). You may use other data 
% file xx and start from load xx.
load xx
% 添加噪声
snr = 30; % 信噪比
xx_noise = awgn(xx, snr, 'measured'); % 添加高斯噪声


for i=113:length(xx)
 for j=1:12
 data_noise(i-112,j)=xx_noise(i+j-12-1);
 end;
end;

save mg_data_noise
plot(data_noise(2600:end,12))