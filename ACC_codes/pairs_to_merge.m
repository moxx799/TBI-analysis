function pairs_lbl = pairs_to_merge(sco,preds,features,ML,CL,selected_ids,Q)
   Qby2=floor(Q/2);
 
    %get pairs from each cluster to be split 
    pairs_lbl=[];

    %combine these pairs from each cluster
    all_pts=[];
    all_scores=[];

    for j=1:numel(selected_ids)
        cnt_y=0;
        cnt_x=0;
        out=cell2mat(selected_ids(j));
        scores=cell2mat(sco(j));
        all_pts=[all_pts;out];
        all_scores=[all_scores;scores];
    end
    
    pairs=nchoosek(1:size(all_pts,1),2);
    for i=1:size(pairs,1)
        x=all_pts(pairs(i,1));
        y=all_pts(pairs(i,2));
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
       if preds(x)==preds(y)
        %consider for X
            val=sum((features(:,x)-features(:,y)).^2)*(1+all_scores(pairs(i,1)))*(1+all_scores(pairs(i,2)))/((1+ml_a_x+cl_a_x)*(1+ml_a_y+cl_a_y));
            cnt_x=cnt_x+1;
            val_X(cnt_x)=val;
            pair_X(cnt_x,:)=[x,y];
       else
            val=sum((features(:,x)-features(:,y)).^2)*(1+ml_a_x+cl_a_x)*(1+ml_a_y+cl_a_y)/((1+all_scores(pairs(i,1)))*(1+all_scores(pairs(i,2))));
            cnt_y=cnt_y+1;
            val_Y(cnt_y)=val;
            pair_Y(cnt_y,:)=[x,y];
       end
    end
    %for each cluster find pairs which have same label, but might need
    %relabeling
     if ~isempty(val_X)
        [~,val_ids_X]=sort(val_X);
        %make sure unique picks
        num_X=0;
        visited_X=[];
        ids_X=[];

        k_X=1;
        while num_X<Qby2 && k_X<=length(val_X)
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
        pairs_lbl=[pairs_lbl;pairs_X];
        clear pair_X
        clear val_X
    end
    if ~isempty(val_Y)
        [~,val_ids_Y]=sort(val_Y);
        %make sure unique picks
        num_Y=0;
        visited_Y=[];
        ids_Y=[];

        k_Y=1;
        while num_Y<Qby2 && k_Y<=length(val_Y)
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
        pairs_lbl=[pairs_lbl;pairs_Y];
    end
end




