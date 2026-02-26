function ML_new=must_link2(ML,num_must_links,features,centroids,cortical_depth)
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
    k=1;
    new_pairs=[];
    pairs=cell2mat(ML(i,1));
    while k<=num_must_links
        pair=randi(length(x_coords),1,1);
        if ~any(ismember(pairs,pair))
            d1=abs(x_coords(pair)-W/2);
            d2=abs(x_coords(pairs)-W/2);
            if (x_coords(pair)-W/2)*(x_coords(pairs)-W/2)<0 %opposite sides
                cost_value=abs(cortical_depth(pair)-cortical_depth(pairs))+lambda*abs(double(d1-d2))+abs(double(y_coords(pair))-double(y_coords(pairs)));
            else
                cost_value=abs(cortical_depth(pair)-cortical_depth(pairs))+lambda*abs(double(d1-d2))+double(2*threshold)+abs(double(y_coords(pair))-double(y_coords(pairs)));
            end
            if min(cost_value)<=threshold
                %ML_new{i,1}=horzcatpair;
                new_pairs=[new_pairs;pair];
                k=k+1;
            end
        end
    end
    ML_new{i,1}=horzcat(pairs,new_pairs');
end


% k=1;
% while k<=num_must_links
%     pair=randi(length(x_coords),2,1);
%     if pair(1)~=pair(2)
%         d1=abs(x_coords(pair(1))-W/2);
%         d2=abs(x_coords(pair(2))-W/2);
%         if (x_coords(pair(1))-W/2)*(x_coords(pair(2))-W/2)<0
%             cost_value=abs(cortical_depth(pair(1))-cortical_depth(pair(2)))+lambda*abs(d1-d2)+abs(y_coords(pair(1))-y_coords(pair(2)));
%         else
%             cost_value=abs(cortical_depth(pair(1))-cortical_depth(pair(2)))+lambda*abs(d1-d2)+2*threshold+abs(y_coords(pair(1))-y_coords(pair(2)));
%         end
%         if cost_value<=threshold
%             ML{k,1}=pair;
%             k=k+1;   
%         end
%     end
% end
end
