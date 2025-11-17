function y=measurement_function(net,u)
%alpha=net.alpha;
%la1=size(alpha,1);
%for i=1:size(alpha,2)
    %alpha1(:,i)=x((i-1)*la1+1:i*la1,1);
%end
%net.alpha=alpha1;
[out ,yll1,yuu1, net]=evalnf1(net,u,u);
y=out;
end