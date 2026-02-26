function [ML_new] = extend_constraints_proximity(ML,centroids,cortical_depth,num)
%extend the Must-links using proximity constraint
%everything close to each other and close cortical depth is a must-link
x_coords=centroids(1,:);
y_coords=centroids(2,:);

lambda=1;

j=1;

diff=100000;
mean_value=0;
while diff>50
    for i=1:1000
        pair=randi(length(x_coords),2,1);
        value(j)=abs(cortical_depth(pair(1))-cortical_depth(pair(2)))+lambda*sqrt(double((x_coords(pair(1))-x_coords(pair(2)))^2+(y_coords(pair(1))-y_coords(pair(2)))^2));
        j=j+1;
    end
    diff=abs(mean_value-mean(value));
    mean_value=mean(value);
end

threshold=(max(value)-min(value))/100;


for i=1:numel(ML)
    new_pairs=[];
    pairs=cell2mat(ML(i));
    %find the nearest num+1 points for each in pairs and then get the ones 
    %that satisfy the criteria are selected 
    for j=1: size(pairs,2)
        nn_ids=knnsearch(centroids',centroids(:,pairs(j))','k',num+1,'SortIndices',true);
        nn_ids=nn_ids(2:end);
        cost_value=abs(cortical_depth(pairs(j))-cortical_depth(nn_ids))+lambda*sqrt(double(power(x_coords(pairs(j))-x_coords(nn_ids),2)+power(y_coords(pairs(j))-y_coords(nn_ids),2)));
        new_pairs=horzcat(new_pairs,nn_ids(cost_value<=threshold));
    end
    ML_new{i}=horzcat(new_pairs,pairs);
end



end

