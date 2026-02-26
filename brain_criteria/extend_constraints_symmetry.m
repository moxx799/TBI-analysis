function [ML_new] = extend_constraints_symmetry(ML,centroids,cortical_depth,num)
%evertyhing symmertic and close cortical depth is a must-link
x_coords=centroids(1,:);
y_coords=centroids(2,:);

W=max(x_coords)+min(x_coords);

lambda=1;
j=1;

threshold=1000;

diff=100000;
mean_value=0;
while diff>50
    for i=1:1000
        pair=randi(length(x_coords),2,1);
        d1=abs(x_coords(pair(1))-W/2);
        d2=abs(x_coords(pair(2))-W/2);
        if (x_coords(pair(1))-W/2)*(x_coords(pair(2))-W/2)<0
            value(j)=abs(cortical_depth(pair(1))-cortical_depth(pair(2)))+lambda*abs(d1-d2)+abs(y_coords(pair(1))-y_coords(pair(2)));
        else
            value(j)=abs(cortical_depth(pair(1))-cortical_depth(pair(2)))+lambda*abs(d1-d2)+2*threshold+abs(y_coords(pair(1))-y_coords(pair(2)));
        end
        j=j+1;
    end
    diff=abs(mean_value-mean(value));
    mean_value=mean(value);
end

threshold=(max(value)-min(value))/100;

for i=1:numel(ML)
    new_pairs=[];
    pairs=cell2mat(ML(i));
    %find the same y_coords num+1 points for each in pairs and then get the ones 
    %that satisfy the criteria are selected 
    for j=1: size(pairs,2)
        nn_ids=knnsearch(centroids(2,:)',centroids(2,pairs(j))','k',10*num+1,'SortIndices',true);
        nn_ids=nn_ids(2:end);
        nn_ids_opp=nn_ids((x_coords(nn_ids)-W/2)*(x_coords(pairs(j))-W/2)<0);
        d1=abs(x_coords(pairs(j))-W/2);
        d2=abs(x_coords(nn_ids_opp)-W/2);
        cost_value=abs(cortical_depth(pairs(j))-cortical_depth(nn_ids_opp))+double(lambda*abs(d1-d2))+double(abs(y_coords(pairs(j))-y_coords(nn_ids_opp)));
        new_pairs=horzcat(new_pairs,nn_ids_opp(cost_value<=threshold));
    end
    ML_new{i}=horzcat(new_pairs,pairs);
end

end

