function mape = MAPE(y_true,y_predict)
y=[];
y_pred=[];
for i=1:length(y_true)
    if y_true(i)>0
        y=[y;y_true(i)];
        y_pred=[y_pred;y_predict(i)];%只统计真实功率不为零的时刻
    end
end
num=length(y_pred);
sum=0;
for i=1:num
    tmp=abs(y(i)-y_pred(i))/(y(i));
    sum=sum+tmp;
end
mape=sum*100/num;