function [mapped_links] = map_constraints(links)
mapped_links=containers.Map;
if ~isempty(links)
    Z = cellfun(@(x)reshape(x,1,[],1),links,'un',0);
    out = cell2mat(Z);
    s=out(:,1);
    t=out(:,2);
    %get graph
    G=graph(s,t);
    unique_nodes=unique(out);
    for i=1:length(unique_nodes)
        node=unique_nodes(i);
        nodes_connected=dfsearch(G,node);
        mapped_links(num2str(node))=nodes_connected(nodes_connected~=node);
    end
end
end

