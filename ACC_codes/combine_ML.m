function ML = combine_ML(ML1,ML2)
    
    Z = cellfun(@(x)reshape(x,1,[],1),[ML1;ML2],'un',0);
    out = cell2mat(Z);
    
    mapping_indices=containers.Map;
    k=1;
    for i=1:length(out)
        mapping_indices(num2str(out(i,1)))=k;
        mapping_indices(num2str(out(i,2)))=k+1;
        k=k+2;
    end
    
    %Keys are the ids in ML, values are graph values
    %don't change Graph
    
    %change indices for graph creation
    for i=1:length(out)
        s(i)=mapping_indices(num2str(out(i,1)));
        t(i)=mapping_indices(num2str(out(i,2)));
    end

    G=graph(s,t);
     
    i=1;
    k=1;
    
    ml_nodes_unique=unique(out);
    testkeys=keys(mapping_indices);
    
    visited_nodes=[];
    
    for i=1:length(ml_nodes_unique)
        j=ml_nodes_unique(i);
        if ~ismember(j,visited_nodes) | isempty(visited_nodes)
            elements=dfsearch(G,mapping_indices(num2str(j))); 
            %G=rmnode(G,elements);
            %delement all explored from graph and ml_nodes_unique
            %in graph remove as per their graph values
            add_points=[];
            for cnt=1:length(elements)
                testind = cellfun(@(x)isequal(x,elements(cnt)),values(mapping_indices));
                %ml_nodes_unique=ml_nodes_unique(ml_nodes_unique~=str2double(testkeys(testind)));
                add_points=[add_points,str2double(testkeys(testind))];
            end
            ML{k,:}=add_points;
            k=k+1;
            visited_nodes=[visited_nodes,add_points];
        end
        i=i+1;
    end
    
%     ml_nodes1=unique(cell2mat(ML1));
%     ml_nodes2=unique(cell2mat(ML2));
%     ml_nodes_unique=unique([ml_nodes1;ml_nodes2]);
%     
%     
%     k=1;
%     i=1;
%     
%     map_ML1=map_constraints(ML1);   
%     map_ML2=map_constraints(ML2);
%     
%     while ~isempty(map_ML1) | ~isempty(map_ML2)
%         j=ml_nodes_unique(i);
%         %add if present in both
%         if isKey(map_ML1,num2str(j)) & isKey(map_ML2,num2str(j))
%             nodes_1=map_ML1(num2str(j));
%             nodes_2=map_ML2(num2str(j));
%             ML{k,:}=[j;nodes_1;nodes_2]';
%             k=k+1;
%             for cnt=1:length(nodes_1)
%                 remove(map_ML1,num2str(nodes_1(cnt)));
%             end
%             remove(map_ML1,num2str(j));
%             for cnt=1:length(nodes_2)
%                 remove(map_ML2,num2str(nodes_2(cnt)));;
%             end
%             remove(map_ML2,num2str(j));
%         else
%             if isKey(map_ML1,num2str(j))
%                 nodes=map_ML1(num2str(j));
%                 ML{k,:}=[j;nodes]';
%                 k=k+1;
%                 for cnt=1:length(nodes)
%                     remove(map_ML1,num2str(nodes(cnt)));
%                 end
%                 remove(map_ML1,num2str(j));
%             else
%                 if isKey(map_ML2,num2str(j))
%                     nodes=map_ML2(num2str(j));
%                     ML{k,:}=[j;nodes]';
%                     k = k+1;
%                     for cnt=1:length(nodes)
%                         remove(map_ML2,num2str(nodes(cnt)));
%                     end
%                     remove(map_ML2,num2str(j));
%                 end
%             end
%         end
%         i=i+1; 
%     end
    
end

