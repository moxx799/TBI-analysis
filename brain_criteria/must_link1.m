function ML_new=must_link1(ML,num_must_links,cortical_depth,centroids)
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
    k=1;
    new_pairs=[];
    pairs=cell2mat(ML(i,1));
    while k<=num_must_links
        pair=randi(length(x_coords),1,1);
        if ~any(ismember(pairs,pair))
            cost_value=abs(cortical_depth(pair)-cortical_depth(pairs))+lambda*sqrt(double(power(x_coords(pair)-x_coords(pairs),2)+power(y_coords(pair)-y_coords(pairs),2)));
            if min(cost_value)<=threshold
                %ML_new{i,1}=horzcatpair;
                new_pairs=[new_pairs;pair];
                k=k+1;
            end
        end
    end
    ML_new{i,1}=horzcat(pairs,new_pairs');
end

