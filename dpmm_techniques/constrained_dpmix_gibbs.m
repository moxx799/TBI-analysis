function [L,assignments,post] = constrained_dpmix_gibbs(X,ML,CL,...
    assignments,prior,post)

% post: posteriors

[N,dim] = size(X);
n_components = size(assignments,2);

% for n = 1:N
for g = 1:size(ML,1) %% for each linked group
%     g
    group_size = length(ML{g});
    Xg = mean(X(ML{g},:)); %%% mean feature of the group    
    cur_z = find(assignments(ML{g}(1), :)); %%% n
    % unseat current group
    assignments(ML{g},cur_z) = 0; %%% n
    
    if post.ns(cur_z) == group_size %%% 1
        % delete not assigned component
        post.Chols(:,:,cur_z) = [];
        assignments(:,cur_z) = [];
        post.ms(cur_z,:) = [];
        post.ns(cur_z) = [];
        post.rs(cur_z) = [];
        post.nus(cur_z) = [];
        post.alphas(cur_z) = [];
        n_components = n_components - 1;
    else
        % omit the current sample
        
        % method 1 (cholupdate has positive definite problem): numerical error ?
%         post.Chols(:,:,cur_z) = cholupdate(post.Chols(:,:,cur_z), ...
%             sqrt(post.rs(cur_z))*post.ms(cur_z,:)', '+');        
%         %%% post.ms(cur_z,:) = post.ms(cur_z,:)*(prior.r + post.ns(cur_z)) - X(n,:);
%         post.ms(cur_z,:) = post.ms(cur_z,:)*(prior.r + post.ns(cur_z)) - group_size*Xg;
%         %%% post.ns(cur_z) = post.ns(cur_z) - 1;
%         post.ns(cur_z) = post.ns(cur_z) - group_size;
%         %%% post.rs(cur_z) = post.rs(cur_z) - 1;
%         post.rs(cur_z) = post.rs(cur_z) - group_size;
%         %%% post.nus(cur_z) = post.nus(cur_z) - 1;
%         post.nus(cur_z) = post.nus(cur_z) - group_size;
%         post.ms(cur_z,:) = post.ms(cur_z,:) / (prior.r + post.ns(cur_z));
%         %%% post.Chols(:,:,cur_z) = cholupdate(post.Chols(:,:,cur_z), X(n,:)', '-');
%         for t = 1:group_size %%%
%             post.Chols(:,:,cur_z) = cholupdate(post.Chols(:,:,cur_z), X(ML{g}(t),:)', '-');
%         end
%         post.Chols(:,:,cur_z) = cholupdate(post.Chols(:,:,cur_z), ...
%             sqrt(post.rs(cur_z))*post.ms(cur_z,:)', '-');
%         %%% post.alphas(cur_z) = post.alphas(cur_z) - 1;
%         post.alphas(cur_z) = post.alphas(cur_z) - group_size;

        % method 2 (cholcov also has positive definite problem)        
%         S_cur_z = post.Chols(:,:,cur_z)' * post.Chols(:,:,cur_z);
%         S_cur_z = S_cur_z + post.rs(cur_z)*post.ms(cur_z,:)'*post.ms(cur_z,:) ...
%             - X(ML{g},:)' * X(ML{g},:);
%         post.ms(cur_z,:) = post.ms(cur_z,:)*(prior.r + post.ns(cur_z)) - group_size*Xg;
%         post.ns(cur_z) = post.ns(cur_z) - group_size;
%         post.rs(cur_z) = post.rs(cur_z) - group_size;
%         post.nus(cur_z) = post.nus(cur_z) - group_size;
%         post.ms(cur_z,:) = post.ms(cur_z,:) / (prior.r + post.ns(cur_z));
%         S_cur_z = S_cur_z - post.rs(cur_z)*post.ms(cur_z,:)'*post.ms(cur_z,:);
%         post.Chols(:,:,cur_z) = cholcov(S_cur_z);
        
        % method 3: remove each instance in a group one at a time
        for t = 1:group_size %%%
            post.Chols(:,:,cur_z) = cholupdate(post.Chols(:,:,cur_z), ...
                sqrt(post.rs(cur_z))*post.ms(cur_z,:)', '+');        
            post.ms(cur_z,:) = post.ms(cur_z,:)*(prior.r + post.ns(cur_z)) - X(ML{g}(t),:);
            post.ns(cur_z) = post.ns(cur_z) - 1;
            post.rs(cur_z) = post.rs(cur_z) - 1;
            post.nus(cur_z) = post.nus(cur_z) - 1;
            post.ms(cur_z,:) = post.ms(cur_z,:) / (prior.r + post.ns(cur_z));
            post.Chols(:,:,cur_z) = cholupdate(post.Chols(:,:,cur_z), X(ML{g}(t),:)', '-');
            post.Chols(:,:,cur_z) = cholupdate(post.Chols(:,:,cur_z), ...
                sqrt(post.rs(cur_z))*post.ms(cur_z,:)', '-');
            post.alphas(cur_z) = post.alphas(cur_z) - 1;
        end       
    end
    
    
    % Dirichlet-multinomial part (prior for existing components and new component)
    % prob = [log(sum(assignments,1)), log(prior.alpha)];
    prob = [log(post.ns(:,1)'),log(prior.alpha)];
%     prob = prob * group_size; %%%

    % Find the tables where current group cannot sit 
    table_cannot = [];
    if ~isnan(CL{g})
        for cn = 1:length(CL{g})
            table_cannot = [table_cannot, find(assignments(ML{CL{g}(cn)}(1),:))];
        end
    end
    table_cannot = unique(table_cannot);
    prob(table_cannot) = -Inf;
    
    table_can = 1:n_components;
    table_can(table_cannot) = [];
    
    % Gaussian-Wishart part (likelihood for existing components)
    for t = 1:group_size %%%
        for z = table_can %%% 1:n_components
            % calculate posteriors when sample n is assigned to z
            Chol = cholupdate(post.Chols(:,:,z),sqrt(post.rs(z))*post.ms(z,:)','+');
            m = post.ms(z,:)*(prior.r+post.ns(z)) + X(ML{g}(t),:);
            num = post.ns(z) + 1;
            r = post.rs(z) + 1;
            nu = post.nus(z) + 1;
            m = m/(prior.r + num);
            Chol = cholupdate(Chol, X(ML{g}(t),:)', '+');
            Chol = cholupdate(Chol, sqrt(r)*m', '-');
            prob(z) = prob(z) + loglikelihood(dim, post.ns(z), post.rs(z), ...
                post.nus(z), post.Chols(:,:,z), num, r, nu, Chol);            
        end
    end
    
    % likelihood for new component
    for t = 1:group_size %%%
        newm = (prior.r*prior.m + X(ML{g}(t),:)) / (prior.r+1);
        newr = prior.r+1;
        newnu = prior.nu + 1;
        newS = prior.S+X(ML{g}(t),:)'*X(ML{g}(t),:)+prior.r*(prior.m'*prior.m)-newr*(newm'*newm);
        newChol = cholcov(newS); % cholcov and chol give the same result
        prob(end) = prob(end) + loglikelihood(dim,0,prior.r,prior.nu,prior.Chol,...
            1,newr,newnu,newChol);
    end
    
    
    % normalize so as to sum to one
    psum = logsumexp(prob,2);  % log(sum(exp(x))
    prob = exp(prob - psum);
    prob = prob/sum(prob); %%%
    
    % sampling assignment
    %%% newassignment = mnrnd(1,[prob(1:end-1), 1-sum(prob(1:end-1))]);
    newassignment = mnrnd(1,prob);
    if isnan(newassignment) % FIX ME
        newassignment
        newassignment = zeros(1,n_components+1);
        [ignore,maxind]=max(prob);
        newassignment(maxind) = 1;
    end
    cur_z = find(newassignment);

    if newassignment(end) == 1 % a new component has been generated
        % initialize posteriors
        assignments = [assignments, zeros(N,1)];
        
        % method 1 (cholcov may have positive definite problem)
%         %%% assignments(n, cur_z) = 1;
%         assignments(ML{g}, cur_z) = 1;
%         %%% post.ns(cur_z) = 1;
%         post.ns(cur_z) = group_size;
%         %%% post.rs(cur_z) = prior.r + 1;
%         post.rs(cur_z) = prior.r + group_size;
%         %%% post.nus(cur_z) = prior.nu + 1;
%         post.nus(cur_z) = prior.nu + group_size;
%         %%% post.ms(cur_z,:) = (prior.r*prior.m+X(n,:))/(prior.r+1);
%         post.ms(cur_z,:) = (prior.r*prior.m + group_size*Xg) / (prior.r+group_size);
%         %%% S = prior.S + X(n,:)'*X(n,:) + prior.r*(prior.m'*prior.m) - ...
%         %%%     post.rs(cur_z)*(post.ms(cur_z,:)'*post.ms(cur_z,:));
%         S = prior.S + X(ML{g},:)'*X(ML{g},:) + prior.r*(prior.m'*prior.m) - ...
%             post.rs(cur_z)*(post.ms(cur_z,:)'*post.ms(cur_z,:));
%         post.Chols(:,:,cur_z) = cholcov(S);
%         %%% post.alphas(cur_z) = prior.alpha + 1;
%         post.alphas(cur_z) = prior.alpha + group_size;
        
        % method 2: add each instance in the group one at a time
        assignments(ML{g}(1), cur_z) = 1;
        post.ns(cur_z) = 1;
        post.rs(cur_z) = prior.r + 1;
        post.nus(cur_z) = prior.nu + 1;
        post.ms(cur_z,:) = (prior.r*prior.m + X(ML{g}(1),:)) / (prior.r+1);
        S = prior.S + X(ML{g}(1),:)'*X(ML{g}(1),:) + prior.r*(prior.m'*prior.m) - ...
            post.rs(cur_z)*(post.ms(cur_z,:)'*post.ms(cur_z,:));
        post.Chols(:,:,cur_z) = cholcov(S);
        post.alphas(cur_z) = prior.alpha + 1;        
        for t = 2:group_size
            assignments(ML{g}(t), cur_z) = 1;
            post.Chols(:,:,cur_z) = cholupdate(post.Chols(:,:,cur_z), ...
                sqrt(post.rs(cur_z))*post.ms(cur_z,:)','+');
            post.ms(cur_z,:) = post.ms(cur_z,:)*(prior.r+post.ns(cur_z)) + X(ML{g}(t),:);
            post.ns(cur_z) = post.ns(cur_z) + 1;
            post.rs(cur_z) = post.rs(cur_z) + 1;
            post.nus(cur_z) = post.nus(cur_z) + 1;
            post.ms(cur_z,:) = post.ms(cur_z,:) / (prior.r + post.ns(cur_z));
            post.Chols(:,:,cur_z) = cholupdate(post.Chols(:,:,cur_z), X(ML{g}(t),:)','+');
            post.Chols(:,:,cur_z) = cholupdate(post.Chols(:,:,cur_z), ...
                sqrt(post.rs(cur_z))*post.ms(cur_z,:)','-');
            post.alphas(cur_z) = post.alphas(cur_z);
        end
        
        n_components = n_components + 1;
    else
        % update the hyperparameters according to sampled assignment
        
        % method 1 (cholupdate has positive definite problem)
%         %%% assignments(n, cur_z) = 1;
%         assignments(ML{g}, cur_z) = 1;        
%         post.Chols(:,:,cur_z) = cholupdate(post.Chols(:,:,cur_z), ...
%             sqrt(post.rs(cur_z))*post.ms(cur_z,:)','+');
%         %%% post.ms(cur_z,:) = post.ms(cur_z,:)*(prior.r+post.ns(cur_z)) + X(n,:);
%         post.ms(cur_z,:) = post.ms(cur_z,:)*(prior.r+post.ns(cur_z)) + group_size*Xg;
%         %%% post.ns(cur_z) = post.ns(cur_z) + 1;
%         post.ns(cur_z) = post.ns(cur_z) + group_size;
%         %%% post.rs(cur_z) = post.rs(cur_z) + 1;
%         post.rs(cur_z) = post.rs(cur_z) + group_size;
%         %%% post.nus(cur_z) = post.nus(cur_z) + 1;
%         post.nus(cur_z) = post.nus(cur_z) + group_size;
%         post.ms(cur_z,:) = post.ms(cur_z,:) / (prior.r + post.ns(cur_z));
%         %%% post.Chols(:,:,cur_z) = cholupdate(post.Chols(:,:,cur_z), X(n,:)','+');
%         for t = 1:group_size %%%
%             post.Chols(:,:,cur_z) = cholupdate(post.Chols(:,:,cur_z), X(ML{g}(t),:)','+');
%         end
%         post.Chols(:,:,cur_z) = cholupdate(post.Chols(:,:,cur_z), ...
%             sqrt(post.rs(cur_z))*post.ms(cur_z,:)','-');
%         %%% post.alphas(cur_z) = post.alphas(cur_z);
%         post.alphas(cur_z) = post.alphas(cur_z) + group_size;        
        
        % method 2: add each instance in the group one at a time
        for t = 1:group_size
            assignments(ML{g}(t), cur_z) = 1;
            post.Chols(:,:,cur_z) = cholupdate(post.Chols(:,:,cur_z), ...
                sqrt(post.rs(cur_z))*post.ms(cur_z,:)','+');
            post.ms(cur_z,:) = post.ms(cur_z,:)*(prior.r+post.ns(cur_z)) + X(ML{g}(t),:);
            post.ns(cur_z) = post.ns(cur_z) + 1;
            post.rs(cur_z) = post.rs(cur_z) + 1;
            post.nus(cur_z) = post.nus(cur_z) + 1;
            post.ms(cur_z,:) = post.ms(cur_z,:) / (prior.r + post.ns(cur_z));
            post.Chols(:,:,cur_z) = cholupdate(post.Chols(:,:,cur_z), X(ML{g}(t),:)','+');
            post.Chols(:,:,cur_z) = cholupdate(post.Chols(:,:,cur_z), ...
                sqrt(post.rs(cur_z))*post.ms(cur_z,:)','-');
            post.alphas(cur_z) = post.alphas(cur_z)+1;
        end
    end

end



L = 0;
% likelihood for Dirichlet process
L = L+n_components*log(prior.alpha);
for z = 1:n_components
    L = L+gammaln(post.ns(z));
end
L = L-gammaln(prior.alpha+N);
L = L+gammaln(prior.alpha);

% likelihood for Gaussian-Wishart
for z = 1:n_components
    L = L - 0.5*post.ns(z)*dim*log(pi);
    L = L - 0.5*dim*log(post.rs(z));
    L = L - post.nus(z)*sum(log(diag(post.Chols(:,:,z))));
    for d = 1:dim
       L = L + gammaln(0.5*(post.nus(z)+1-d));
    end
end

end



% -------------------------------------------------------------------------

function [L] = loglikelihood(dim,num0,r0,nu0,Chol0,num,r,nu,Chol)
L = 0.0;
L = L-0.5*num*dim*log(pi);
L = L+0.5*num0*dim*log(pi);
L = L-0.5*dim*log(r);
L = L+0.5*dim*log(r0);
L = L-nu*sum(log(diag(Chol)));
L = L+nu0*sum(log(diag(Chol0)));
global gammaterm_n;
if isnan(gammaterm_n(num))
    gammaterm_n(num) = 0;
    for d = 1:dim
        gammaterm_n(num) = gammaterm_n(num)+gammaln(0.5*(nu+1-d));
        gammaterm_n(num) = gammaterm_n(num)-gammaln(0.5*(nu0+1-d));
    end
end
L = L+gammaterm_n(num);
end

function [L] = loglikelihood2(dim,num0,r0,nu0,Chol0,num,r,nu,Chol)
L = 0.0;
L = L-0.5*num*dim*log(pi);
L = L+0.5*num0*dim*log(pi);
L = L-0.5*dim*log(r);
L = L+0.5*dim*log(r0);
L = L-nu*sum(log(diag(Chol)));
L = L+nu0*sum(log(diag(Chol0)));
for d = 1:dim
    L = L+gammaln(0.5*(nu+1-d));
    L = L-gammaln(0.5*(nu0+1-d));
end
end