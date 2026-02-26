function [sampled_mixtures, sampled_warpings, nll,...
    hist_assignments, acceptance_rate] =...
    gplvm_dpmix_mrf(latent_dimension, n_components, Y, Y_ind, options)
% GP-LVM with mixture of Gaussians latent p(X).
%
% latent_dimension is the dimension of the latent space.
% n_components is the number of mixture components.
% Y is the observed data.
%
% labels is an integer starting at 1 for the observed class label,
% and NaN for unobserved. labels are used only for visulization!!!
%
% This version generates samples from the posterior instead of 
% maximizing likelihood.  It works by alternatively sampling p(c|x) and p(x|c).
%
% Tomo and David
% April 2012


% if nargin < 4; labels = []; end

[N,input_dimension] = size(Y);
num_iters = 100;

% Default options for hybrid monte calro
hmc_options.num_iters = 1;  % !
hmc_options.Tau = 25;
hmc_options.epsilon = 0.001 * sqrt(N);
hmc_options.isPlot = 0;

% Default model options.
isDP = 1;
isGP = 1;
isSamplingDPparameter = 0;
% isPlot = 0;
isFixedGauss = 0;
isGPLVMinit = 0;
isMovie = 0;
% prior_r = 1;
prior_alpha = 1;

% Default plotting options.
plot_options.circle_size = 0.1;
plot_options.circle_alpha = 0.15;
plot_options.num_points = 1000;

if isfield( options, 'prior_r' )
    prior_r = options.prior_r;
end
if isfield( options, 'prior_alpha' )
    prior_alpha = options.prior_alpha;
end
if isfield( options, 'isMovie' )
    isMovie = options.isMovie;
end
if isfield( options, 'isPlot' )
    isPlot = options.isPlot;
end
if isfield( options, 'isFixedGauss')
    isFixedGauss = options.isFixedGauss;
end
if isfield( options, 'isDP' )
    isDP = options.isDP;
end
if isfield( options, 'isSamplingDPparameter' )
    isSamplingDPparameter = options.isSamplingDPparameter ;
end
if isfield( options, 'num_iters' )
    num_iters = options.num_iters;
end
if isfield( options, 'epsilon' )
    hmc_options.epsilon = options.epsilon;
end
if isfield( options, 'Tau' )
    hmc_options.Tau = options.Tau;
end
if isfield( options, 'hmc_isPlot' )
    hmc_options.isPlot = options.hmc_isPlot;
end
if isfield( options, 'no_warp' )
    hmc_options.epsilon = options.no_warp;
end
if isfield( options, 'isGP' )
    isGP = options.isGP;
end
if isfield( options, 'isGPLVMinit' )
    isGPLVMinit = options.isGPLVMinit;
end
if isfield( options, 'isback' )
    hmc_options.isback = options.isback;
end
if isfield( options, 'circle_size' )
    plot_options.circle_size = options.circle_size;
end
if isfield( options, 'circle_size' )
    plot_options.circle_alpha = options.circle_alpha;
end
if isfield( options, 'circle_size' )
    plot_options.num_points = options.num_points;
end

% Centering
%Y = Y-repmat(mean(Y,1),N,1);

% Initalize X as same as the observed data Y
if isGP == 0
    latent_dimension = input_dimension;
end
if latent_dimension == input_dimension
    init_X = Y;
elseif isGPLVMinit == 1
%     gplvm_options = [];
%     gplvm_params = gplvm_original(Y,latent_dimension,gplvm_options); % PCA
%     init_X = gplvm_params.X;    
    [init_X, ~] = compute_mapping(Y, 'PCA', latent_dimension);
elseif latent_dimension <= input_dimension
    init_X = Y(:,1:latent_dimension);
else
    init_X(:,1:input_dimension) = Y;
    init_X(:,input_dimension+1:end) = 0;
end
if sum(sum(init_X)) == 0
    init_X = init_X + randn(N,latent_dimension);
end

% Initialize kernel hyperparameters.
log_hypers.alpha = -1;   % log of alpha (default:-1)
log_hypers.betainv = -1; % log of betainv (default:-1)
log_hypers.gamma = -1;   % log of gamma (default:-1), gamma = 1/(l^2)

% Set priors for Gaussian-Wishart
prior.r = prior_r;
prior.nu = latent_dimension;
prior.S = options.prior_S;%0.05*eye(latent_dimension);
prior.m = zeros(1,latent_dimension);% mean(init_X);%% 
prior.Chol = cholcov(prior.S);

% Dirichlet prior (for component weights)
prior.alpha = prior_alpha;
% Dirichlet parameter prior(beta prior paramters for alpha)
prior.a = 1;
prior.b = 1;

if n_components == 0 %sequential initalization
    n_components = 1;
    assignments = zeros(N,1);
    assignments(1,1) = 1;
else
% initialize assigments with kmeans
    assignments = zeros(N,n_components);
    cidx = kmeans(init_X,n_components,'emptyaction','singleton');
    for z = 1:n_components
        assignments(cidx==z,z) = 1;
    end

%     class_id = ceil(n_components*rand(N,1));
%     for t = 1:N
%        assignments(t,class_id(t)) = 1; 
%     end
end
% assignments(1:length(train_labels),:) = zeros;
% for c = unique(train_labels)'
%     assignments(find(train_labels==c),c) = 1;
% end


% initialize posteriors
post.ns = NaN(n_components,1);
post.rs = NaN(n_components,1);
post.nus = NaN(n_components,1);
post.ms = NaN(n_components,latent_dimension);
post.Chols = NaN(latent_dimension,latent_dimension,n_components);
post.alphas = NaN(n_components,1);

% Put all the parameters that will be optimized into a struct.
params.X = init_X;
params.log_hypers = log_hypers;

global gammaterm_n;
gammaterm_n = NaN(N,1);

acceptance_rate = 0;
arate_cnt = 0;
arate_start = 100;


% compute pairwise Euclidean distance
if(options.mrf)
    Dmat = zeros(N,N);
    for d = 1:N
        for e = 1:N
            if(e>d)
                Dmat(d,e) = norm(Y_ind(:,d)-Y_ind(:,e));
            else
                Dmat(d,e) = Dmat(e,d);
            end
        end
    end
end

% Main inference loop
for i = 1:num_iters
    disp(['Iteration ' num2str(i) '/' num2str(num_iters) ':' ' num_cluster = ' num2str(size(assignments,2))])

    % Calculate posteriors for Gaussian-Wishart hyper-parameters.
    % (integrate out means and covariances of latent Gaussians, exactly).
    if isFixedGauss == 0
        for z = 1:n_components
            post.ns(z) = sum(assignments(:,z),1);
            post.alpha(z) = prior.alpha+post.ns(z);
            post.rs(z) = prior.r+post.ns(z);
            post.nus(z) = prior.nu+post.ns(z);
            if post.ns(z) > 0
                Xz = params.X(assignments(:,z)==1,:);
                post.ms(z,:) = (prior.r*prior.m+sum(Xz,1))/(prior.r+post.ns(z));
                S = prior.S+Xz'*Xz+prior.r*(prior.m'*prior.m)-post.rs(z)*(post.ms(z,:)'*post.ms(z,:));
                post.Chols(:,:,z) = cholcov(S);
            else
                % Store covariances in Cholesky form.
                post.ms(z,:) = prior.m;
                post.Chols(:,:,z) = cholcov(prior.S);
            end
        end
        
        % Sampling cluster assignments conditioned on x locations.
        if isDP == 1
            if(options.mrf)
                [L,assignments,post] = gaussian_dpmixture_gibbsstep_mrf(...
                    params.X,assignments,prior,post,Dmat,options.mrf_n,options.mrf_lambda);
            else
                [L,assignments,post] = gaussian_dpmixture_gibbsstep(...
                    params.X,assignments,prior,post);
            end
        else
            [L,assignments,post] = gaussian_mixture_gibbsstep(params.X,assignments,prior,post);
        end
        hist_assignments{i} = assignments ;
        
        n_components = size(assignments,2);
        Ls(i) = L;
        
        Ks(i) = numel(find(sum(assignments,1)>0));
        
        if isSamplingDPparameter == 1
            prior.alpha = sampling_dphyperparameter(prior.alpha,N,n_components,...
                prior.a,prior.b);
        end
    else
        Ls(i) = 0;
        Ks(i) = 1;
        hist_assignments{i} = NaN;
    end
    
    
    % Sampling X and GP-LVM hypers given cluster assignments
    % using Hamiltonian Monte Carlo
    % ==================================================

    if isGP == 1
        % Convert structure of parameters into a vector.
        unwrapped_params = unwrap( params );
        try
            if isFixedGauss == 0
                %checkgrad('joint_likelihood_integrate',...
                %    unwrapped_params, 1e-6, ...
                %    Y, assignments, params, prior );
                [unwrapped_params, nll(i), arate0] = hmc(@joint_likelihood_integrate, unwrapped_params, ...
                    hmc_options, Y, assignments, params, prior );
                if i > arate_start
                    acceptance_rate = acceptance_rate+arate0;
                    arate_cnt = arate_cnt+1;
                end
                %disp(arate/i);
                %[unwrapped_params] = nuts_da(@joint_likelihood_integrate,1,100,unwrapped_params',0.6,Y,assignments,params,prior);
                %nll(i) = joint_likelihood_integrate(unwrapped_params,Y,assignments,params,prior);
                %minfunc_options = [];
                %minfunc_options.useMex = 0;
                %[unwrapped_params, nll(i)] = minFunc(@joint_likelihood_integrate, unwrapped_params, ...
                %    minfunc_options, Y, assignments, params, prior );                
            else
                %checkgrad('joint_likelihood_fixedgaussian',...
                %    unwrapped_params, 1e-6, ...
                %    Y, assignments, params, prior );
                [unwrapped_params, nll(i)] = hmc(@joint_likelihood_fixedgaussian, unwrapped_params, ...
                    hmc_options, Y, assignments, params, prior );
            end
        catch
            nll(i) = NaN;
            unwrapped_params = unwrap( params );
            fprintf('R');
            %hmc_options.eplison = hmc_options.epsilon / 2;
        end
        % Re-pack parameters.
        params = rewrap( params, unwrapped_params );
    else
        nll(i) = -L;
    end
    
   % save GPLVM params
    run_hypers_alpha(i) = exp( params.log_hypers.alpha ) ;
    run_hypers_inv_beta(i) = exp( params.log_hypers.betainv ) ;
    run_hypers_gamma(i) = exp( params.log_hypers.gamma ) ;

    %save normal-Wishart posteriors and GPLVM parameters
    sampled_mixtures(i) = post;
    sampled_warpings(i) = params;
    
    %drawing

        
end

acceptance_rate = acceptance_rate/arate_cnt;

end
