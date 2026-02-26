function [pairs_X,pairs_Y] = pairs_to_label(sco,preds,centroids,features,ML,CL,selected_ids,Q)

Qby2=floor(Q/2);

%concatenate
all_selected_ids=cell2mat(selected_ids');
all_sco=cell2mat(sco');

%pairs=nchoosek(1:length(selected_ids),2);
% ML_map=map_constraints(ML);
% CL_map=map_constraints(CL);


cnt_x=0;
cnt_y=0;

pairs=nchoosek(1:length(all_selected_ids),2);
% for all pairs, get eligible pairs
for i=1:size(pairs,1)
    x=all_selected_ids(pairs(i,1));
    y=all_selected_ids(pairs(i,2));
    ml_a_x=0;
    cl_a_x=0;
    ml_a_y=0;
    cl_a_y=0;
    if ismember(x,[ML{:}])%isKey(ML_map,num2str(cluster_ids(j)))
        k=1;
        while (ml_a_x==0 || k<numel(ML)) 
            if ismember(x,ML{k})
                ml_a_x=length(ML{k})-1;
            end
            k=k+1;
        end
    end
    if ismember(y,[ML{:}])%isKey(ML_map,num2str(cluster_ids(j)))
        k=1;
        while (ml_a_y==0 || k<numel(ML)) 
            if ismember(y,ML{k})
                ml_a_y=length(ML{k})-1;
            end
            k=k+1;
        end
    end
    if ismember(x,[CL{:}])%isKey(ML_map,num2str(cluster_ids(j)))
        k=1;
        while (cl_a_x==0 || k<numel(CL)) 
            if ismember(x,CL{k})
                cl_a_x=length(CL{k})-1;
            end
            k=k+1;
        end
    end
    if ismember(y,[CL{:}])%isKey(ML_map,num2str(cluster_ids(j)))
        k=1;
        while (cl_a_y==0 || k<numel(CL)) 
            if ismember(y,CL{k})
                cl_a_y=length(CL{k})-1;
            end
            k=k+1;
        end
    end
    
    max_x_coords=max(centroids(1,:));
    max_y_coords=max(centroids(2,:));
    
    if preds(x)==preds(y)
        %consider for X
        %val=sum((features(:,x)-features(:,y)).^2)*(1+all_sco(pairs(i,1)))*(1+all_sco(pairs(i,2)))/((1+ml_a_x+cl_a_x)*(1+ml_a_y+cl_a_y));
        val=0.000001*sqrt(sum((centroids(:,x)-centroids(:,y)).^2))+(1+all_sco(pairs(i,1)))*(1+all_sco(pairs(i,2)))/((1+ml_a_x+cl_a_x)*(1+ml_a_y+cl_a_y));
        cnt_x=cnt_x+1;
        val_X(cnt_x)=val;
        pair_X(cnt_x,:)=[x,y];
    else
        %consider for Y
        %val=sum((features(:,x)-features(:,y)).^2)*(1+ml_a_x+cl_a_x)*(1+ml_a_y+cl_a_y)/((1+all_sco(pairs(i,1)))*(1+all_sco(pairs(i,2))));
        val=0.000001*sqrt(sum((centroids(:,x)-centroids(:,y)).^2))+(1+ml_a_x+cl_a_x)*(1+ml_a_y+cl_a_y)/((1+all_sco(pairs(i,1)))*(1+all_sco(pairs(i,2))));
        cnt_y=cnt_y+1;
        val_Y(cnt_y)=val;
        pair_Y(cnt_y,:)=[x,y];
    end
end

if exist('val_X','var')
    [~,val_ids_X]=sort(val_X);
    %make sure unique picks
    num_X=0;
    visited_X=[];
    ids_X=[];

    k_X=1;
    while num_X<Qby2
        id_x=val_ids_X(length(val_X)-k_X+1);
        if isempty(visited_X)
            ids_X=[ids_X;id_x];
            visited_X=[visited_X,pair_X(id_x,:)];
            num_X=num_X+1; 
        else
            if ~(any(ismember(visited_X,pair_X(id_x,1))) || any(ismember(visited_X,pair_X(id_x,2))))
                ids_X=[ids_X;id_x];
                visited_X=[visited_X,pair_X(id_x,:)];
                num_X=num_X+1; 
            end
        end
        k_X=k_X+1;
    end
    pairs_X=pair_X(ids_X,:);
else 
    pairs_X=[];
end

if exist('val_Y','var')
    [~,val_ids_Y]=sort(val_Y);
    num_Y=0;
    visited_Y=[];
    ids_Y=[];

    k_Y=1;
    while num_Y<Qby2
        id_y=val_ids_Y(k_Y);
        if isempty(visited_Y)
            ids_Y=[ids_Y;id_y];
            visited_Y=[visited_Y,pair_Y(id_y,:)];
            num_Y=num_Y+1; 
        else
            if ~(any(ismember(visited_Y,pair_Y(id_y,1))) || any(ismember(visited_Y,pair_Y(id_y,2))))
                ids_Y=[ids_Y;id_y];
                visited_Y=[visited_Y,pair_Y(id_y,:)];
                num_Y=num_Y+1; 
            end
        end
        k_Y=k_Y+1;
    end
    pairs_Y=pair_Y(ids_Y,:);
    else
        pairs_Y=[];
    end
end


