;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Extensions and Global Settings
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
extensions [csv table nw palette rngs stats string]
;; nw = Network; palette = color palette; rngs = Random Number Generator Streams; stats = Statistics; csv = CSV file handling


globals [
  agentes-csv              ; Stores agent data from CSV
  links-csv                ; Stores connection data from CSV
  agent-table              ; Hash table for quick agent lookup
  fixed-num-agents         ; total number of agents
  num-links                ; total number of links
  avg-degree               ; average degree (number of connections per node)
  avg-weighted-degree      ; average weighted degree
  clustering-coefficient   ; measures how well nodes cluster together
  network-robustness       ; indicator of overall network connectivity and resilience
  num-communities          ; number of communities
  iteration-counter        ; Counter for simulation iterations
  total-water-consumption  ; Total water consumption in the network
  total-adopted            ; Total number of agents that adopted the behavior
  total-not-adopted        ; Total number of agents that have not adopted the behavior
  rate-high-bet            ; Proportion of agents with high betweenness centrality  (bridge between other nodes)
  rate-low-bet             ; Proportion of agents with low betweenness centrality
  rate-high-deg            ; Proportion of agents with high degree centrality (direct connections a node has)
  rate-low-deg             ; Proportion of agents with low degree centrality
  rate-high-eig            ; Proportion of agents with high eigenvector centrality  (influence based on its connections to other important nodes)
  rate-low-eig             ; Proportion of agents with low eigenvector centrality
  general-campaign
  targeted-general-campaign
  total-general-campaign-received
  total-targeted-campaign-received
  campaign-executed?
]

breed [people person]

people-own [
  id
  original-region                ; [1 to 33] Original region of the agent - RA
  age                            ; [0 to 102]
  income                         ; [7.76 to 92,124.9] Income of the agent - revenu
  education                      ; [1 to 8] Education level of the agent - scolarisation: 1 No instruction, 2 Incomplete primary education or equivalent, 3 Complete primary education or equivalent, 4 Incomplete secondary education or equivalent, 5 Complete secondary education or equivalent, 6 Incomplete higher education or equivalent, 7 Complete higher education, 8 Unclassified.
  housing                        ; [1 to 5] 1 Apartment, 2 House outside a gated community, 3 House in a gated community, 4 Room, 5 Studio/Flat.
  consumption-rate-initial       ; [9 to 1203] Water consumption rate (l/capita/day)
  consumption-rate-final
  change-threshold               ; [0.0, 1.0]  Resistance to behavior change - Higher values mean the agent is more resistant to change, lower values mean the agent adopts new behaviors more easily.
  communication-bias             ; [0.0, 1.0] random-float 0.5 Bias in communication - Higher values mean the agent is more selective when interacting, lower values mean the agent interacts more broadly with different types of neighbors.
  adopted-behavior?              ; Whether the agent has adopted the new behavior
  adoption-tick                  ; Saves the tick in which the agent adopted the behavior
  neighbors-list                 ; List of neighbors in the small-world network
  received-campaign-intervention?;Tracks if an agent was influenced by the campaign
  centrality-interdependence     ; Measures how often a node acts as a bridge in the network
  centrality-proximity           ; Measures how close a node is to all other nodes in the network
  centrality-degree              ; Measures the number of direct connections
  centrality-eigenvector         ; Measures the influence of an agent in the network
]

undirected-link-breed [edges edge]
edges-own [
  weight                          ; [1 to 4]
]


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;  Setup and initialization procedures
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

to setup
  clear-all
  setup-world
  set agent-table table:make                                     ; Initialize table for fast lookups
  load-agents "noeud_merge_processed_nettoye_agents_art2.csv"
  load-links "liens_art2.csv"
  set fixed-num-agents 200
  create-agents-from-csv                                         ; Create the initial agents
  create-connected-agents                                        ; Create agents connected to the create-agents-from-csv
  create-links                                                   ; Create links between all agents

  ; Configure campaign settings based on the chooser
  if auto-run-scenario = "no-campaign" [
    set general-campaign false
    set targeted-general-campaign false
    print "no-campaign ACTIVATED!"
  ]
  if auto-run-scenario = "general-campaign" [
    set general-campaign true
    set targeted-general-campaign false
    print "general-campaign ACTIVATED!"
  ]
  if auto-run-scenario = "targeted-campaign" [
    set general-campaign false
    set targeted-general-campaign true
    print "targeted-general-campaign ACTIVATED!"
  ]
  ;print (word "targeted-general-campaign? = " targeted-general-campaign)

  update-neighbors-list                                          ; Updates neighbor lists after links are created
  set iteration-counter 0

  ;; Print available regions in the simulation
  print-unique-regions

  ;; Set a small percentage of agents to have already adopted the behavior
  ask n-of (count people * 0.05) people [                        ; 5% of agents adopt the behavior initially
    set adopted-behavior? true
    let adoption-intensity (1 - change-threshold)
    set color palette:scale-scheme "Sequential" "Greens" 5 adoption-intensity 0 1
  ]
  calculate-network-metrics
  update-agent-size
  apply-network-layout
  set campaign-executed? false

  setup-plot
  reset-ticks
;  print "Setup complete! Press 'go' to start the simulation."
end

to setup-world
  ask patches [set pcolor black]
  rngs:init
  rngs:set-seed 0 0
end

to load-agents [file]
  set agentes-csv but-first csv:from-file file
;  print (word "Number of agents loaded: " length agentes-csv)  ; Debugging message
end

to load-links [file]
  set links-csv but-first csv:from-file file  ; Ignore header
;  print (word "Number of links loaded: " length links-csv)  ; Debugging message
end

to create-agents-from-csv
  let ids-in-network []  ;; To store all IDs involved in links

  ;; Extract unique agent IDs from the link CSV (source and target)
  foreach links-csv [ row ->
    set ids-in-network lput item 0 row ids-in-network
    set ids-in-network lput item 1 row ids-in-network
  ]
  set ids-in-network remove-duplicates ids-in-network

  ;; Keep only rows from agentes-csv whose IDs are in the links
  let valid-agents filter [ row -> member? item 0 row ids-in-network ] agentes-csv

  ;; Try multiple times to randomly select 200 agents with all 33 RAs
  let selected-agents []
  let tries 0

  while [length selected-agents != fixed-num-agents and tries < 100] [
    set selected-agents n-of fixed-num-agents valid-agents
    let regions remove-duplicates map [r -> item 2 r] selected-agents
    if length regions != 33 [
      set selected-agents []
    ]
    set tries tries + 1
  ]

  if empty? selected-agents [
    user-message "Could not sample 200 agents with all 33 regions after 100 tries."
    stop
  ]

  ;; Create agents from selected rows
  foreach selected-agents [ row ->
    let agent-id item 0 row
    create-people 1 [
      set id agent-id
      set original-region item 2 row
      set age item 3 row
      set income item 4 row
      set education item 5 row
      set housing item 6 row
      set consumption-rate-initial item 7 row
      set consumption-rate-final precision (item 7 row) 2
      set change-threshold max (list 0 min (list 1 random-normal 0.7 0.2))
      set communication-bias max (list 0 min (list 1 random-normal 0.25 0.1))
      set adopted-behavior? false
      set received-campaign-intervention? false
      set color palette:scale-scheme "Sequential" "Reds" 5 change-threshold 0 1
      set shape "person"
      set size 1.5
      setxy random-xcor random-ycor
      table:put agent-table agent-id self
    ]
  ]
end


to create-connected-agents
  let connected-ids []                        ; List to store IDs of connected agents

  ;; Find all agents connected to the agents-from-csv
  foreach links-csv [ row ->
    let source-id item 0 row
    let target-id item 1 row
    let weight item 3 row

    ;; If the source or target is in the agents-from-csv, add the other to the list
    if (table:has-key? agent-table source-id) [
      set connected-ids lput target-id connected-ids
    ]
    if (table:has-key? agent-table target-id) [
      set connected-ids lput source-id connected-ids
    ]
  ]
  set connected-ids remove-duplicates connected-ids  ; Remove duplicates

  ;; Create agents for the connected IDs
  foreach agentes-csv [ row ->
    let agent-id item 0 row
    if (member? agent-id connected-ids) and (not table:has-key? agent-table agent-id) [
      create-people 1 [
        set id agent-id
        set original-region item 2 row
        set age item 3 row
        set income item 4 row
        set education item 5 row
        set housing item 6 row
        set consumption-rate-initial item 7 row
        set consumption-rate-final precision (item 7 row) 2                                   ; Initialize final consumption rate
        set change-threshold max (list 0.1 min (list 1.0 random-normal 0.7 0.2))
        set adopted-behavior? false  ; Default behavior adoption stat
        set received-campaign-intervention? false
        set communication-bias max (list 0 min (list 1 random-normal 0.25 0.1))
        set color palette:scale-scheme "Sequential" "Reds" 5 change-threshold 0 1
        set shape "person"
        set size 1.5  ; Set agent size
        setxy random-xcor random-ycor                                              ; Place agents randomly in the space
        table:put agent-table agent-id self                                        ; Store agent in table for quick retrieval
      ]
;     print (word "Created connected agents: " agent-id)
    ]
  ]
end

to create-links
  foreach links-csv [ row ->
    let source-id item 0 row
    let target-id item 1 row
    let link-weight item 3 row

    if (table:has-key? agent-table source-id) and (table:has-key? agent-table target-id) [
      let source-agent table:get agent-table source-id
      let target-agent table:get agent-table target-id

      ;; Check if the link already exists before creating a new one
      if not any? edges with [ (end1 = source-agent and end2 = target-agent) or
                               (end1 = target-agent and end2 = source-agent)] [
        ask source-agent [
          create-edge-with target-agent [
            set weight link-weight
          ]
        ]
      ]
    ]
  ]
;  print "Link creation complete."
end


to update-neighbors-list
  ask people [
    set neighbors-list [id] of link-neighbors  ; Store the IDs of connected neighbors
  ]
end

to print-unique-regions
  ;; Print the list of unique regions in ascending order
  let sorted-regions sort unique-regions
  print (word "Regions present in the simulation: " sorted-regions)
end


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Main Loop and Simulation Run
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

to run-simulation-step
  ;; Se for o primeiro tick e a campanha ainda não foi executada, aplica a campanha
  if (ticks = 0) and (not campaign-executed?) [
    apply-campaigns
  ]

  ;; Stop if no agents are present
  if not any? people [ stop ]

  ;; Agents interact with their neighbors and decide whether to adopt the behavior
  ask people with [consumption-rate-final > 50] [
    interact-with-neighbors
    decide-to-adopt
    update-water-consumption
  ]

  ;; Interface and network updates
  update-agent-colors
  update-agent-size
  apply-network-layout
  rewire-links
  update-neighbors-list
  update-global-metrics
  update-plot

  compare-adoption-by-centrality
  update-centrality-plot
  update-adoption-plot

  ;; Check if all agents have adopted the behavior
  if (count people with [adopted-behavior?] = count people) [
    print "All agents have adopted the behavior. Simulation over!"
    if num-simulations = 1 [
      export-results iteration-counter ticks
    ]
    stop
  ]

  ;; Terminates after 100 ticks
  if ticks >= 100 [
    print "Limit of 100 ticks reached. Simulation over!"
    if num-simulations = 1 [
      export-results iteration-counter ticks
    ]
    stop
  ]

  ;; Advance the simulation by one tick
  tick
end

to run-scenario [scenario]
  ;; If there are multiple simulations, run them all
  if num-simulations > 1 [
    run-multiple-simulations
    stop
  ]

  setup

  ;; Sets the scenario based on the input
  if scenario = "no-campaign" [
    set general-campaign false
    set targeted-general-campaign false
  ]
  if scenario = "general-campaign" [
    set general-campaign true
    set targeted-general-campaign false
  ]
  if scenario = "targeted-campaign" [
    set general-campaign false
    set targeted-general-campaign true
  ]

  ;; Automatically runs the simulation to the end
  while [ticks < 100 and any? people with [not adopted-behavior?]] [
    run-simulation-step
  ]

  ;; Exports results correctly with simulation number and ticks
  export-results 1 ticks  ;; Single simulation, set `1` as the identifier

  stop
end


to go
  ;; Run multiple simulations if needed
  if num-simulations > 1 [
    run-multiple-simulations
    stop
  ]

  ;; Ensure the simulation only runs once per step
  if not any? people [ stop ]

  apply-campaigns

  ;; Agents interact with their neighbors and decide whether to adopt the behavior
  ask people with [consumption-rate-final > 50] [
    interact-with-neighbors
    decide-to-adopt
    update-water-consumption
  ]

  ;; Interface and network updates
  update-agent-colors
  update-agent-size
  apply-network-layout
  rewire-links
  update-global-metrics
  update-plot

  compare-adoption-by-centrality
  update-centrality-plot
  update-adoption-plot

  ;; Check if all agents have adopted the behavior
  if (count people with [adopted-behavior?] = count people) [
    print "All agents have adopted the behavior. Simulation over!"
    export-results iteration-counter ticks
    stop
  ]

  ;; Terminates after 100 ticks
  if ticks >= 100 [
    print "Limit of 100 ticks reached. Simulation over!"
    export-results iteration-counter ticks
    stop
  ]

  ;; Advance the simulation by one tick
  tick
end

to run-multiple-simulations
  print "Auto-run activated: Running multiple simulations..."
  set iteration-counter 0

  repeat num-simulations [
    set campaign-executed? false  ;
    let i iteration-counter + 1
    print (word "Starting simulation " i " of " num-simulations)

    setup  ;; Reset the model


    ;; Run the simulation until termination condition
    while [ticks < 100 and any? people with [not adopted-behavior?]] [
      run-simulation-step
    ]

    ;; Export results
    export-results i ticks
    print (word "Simulation " i " completed at tick: " ticks)

    set iteration-counter i
  ]

  print "All simulations completed!"
  stop
end

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Campaign procedures
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

to apply-campaigns
  ;; Executes only on tick 0 and if not already applied
  if (ticks = 0) and (not campaign-executed?) [
    if general-campaign [
      print "Calling general-campaign..."
      dynamic-campaigns
      print (word "General Campaign Reach: " total-general-campaign-received)
    ]
    if targeted-general-campaign [
      print "Entrou no if targeted-general-campaign!"
      print "Calling targeted-campaign-automatic..."
      targeted-campaign-automatic
      print (word "Targeted Campaign Reach: " total-targeted-campaign-received)
    ]
    set campaign-executed? true  ; Marca como executado
  ]
end


to dynamic-campaigns
    let non-adopted people with [not adopted-behavior?]
    let num-new-interventions min (list (count non-adopted) (count people * 0.05))  ; Ensure we do not exceed available agents

    if num-new-interventions > 0 [
      ask max-n-of num-new-interventions non-adopted [random-float 1] [
        set adopted-behavior? true
        set received-campaign-intervention? true
        set color 125  ;; New intervention applied over time
      ]
    ]

  ;; General interventions applied to 10% of the population (Total)
  let num-interventions round (count people * 0.1)

  ;; Influential mediators (agents with high betweenness centrality)
  ask max-n-of num-interventions people [centrality-interdependence] [
    set adopted-behavior? true
    let intensity centrality-interdependence                                    ; Define the intensity variable
    set color palette:scale-scheme "Sequential" "Oranges" 5 intensity 0 1
    set total-general-campaign-received total-general-campaign-received + 1
  ]

  ;; Rapid spreaders (agents with high closeness centrality)
  ask max-n-of num-interventions people [centrality-proximity] [
    set adopted-behavior? true
    let intensity centrality-proximity  ;; Define the intensity variable
    set color palette:scale-scheme "Sequential" "Oranges" 5 intensity 0 1
    set total-general-campaign-received total-general-campaign-received + 1
  ]

  ;; Highly connected agents (degree centrality)
  ask max-n-of num-interventions people [centrality-degree] [
    set adopted-behavior? true
    let intensity centrality-degree  ;; Define the intensity variable
    set color palette:scale-scheme "Sequential" "Oranges" 5 intensity 0 1
    set total-general-campaign-received total-general-campaign-received + 1
  ]

  ;; Influential agents based on eigenvector centrality
  ask max-n-of num-interventions people [centrality-eigenvector] [
    set adopted-behavior? true
    let intensity centrality-eigenvector  ;; Define the intensity variable
    set color palette:scale-scheme "Sequential" "Oranges" 5 intensity 0 1
    set total-general-campaign-received total-general-campaign-received + 1
  ]

  ;; Control group - no intervention applied
  ask n-of num-interventions people [
    set color 0  ;; These agents receive no intervention
  ]
end

to targeted-campaign [target-regions]
  ;print "Targeted campaigns ACTIVATED!"

  let initial-num round (count people with [not adopted-behavior?] * 0.05)
  if initial-num > 0 [
    ask n-of initial-num people with [not adopted-behavior?] [
      set adopted-behavior? true
      set received-campaign-intervention? true
      set color 125  ;; Atualiza a cor para indicar intervenção inicial
    ]
  ]

  ;; Select only agents that belong to the target regions and have not yet adopted the behavior
  let target-agents people with [(member? original-region target-regions) and not adopted-behavior?]

  ifelse any? target-agents [
  ;print (word "Applying targeted campaign to regions: " target-regions)

  ;; Define the number of interventions based on 10% of the selected population
  let num-interventions round (count target-agents * 0.1)

  ;; **Step 1: Influence in the Network**
  ask max-n-of num-interventions target-agents [centrality-eigenvector] [
    set adopted-behavior? true
    set received-campaign-intervention? true
    let intensity centrality-eigenvector
    set color palette:scale-scheme "Sequential" "Oranges" 5 intensity 0 1
      set total-targeted-campaign-received total-targeted-campaign-received + 1
  ]

  ;; **Step 2: Agents with High Degree Centrality**
  ask max-n-of num-interventions target-agents [centrality-degree] [
    set adopted-behavior? true
    set received-campaign-intervention? true
    let intensity centrality-degree
    set color palette:scale-scheme "Sequential" "Oranges" 5 intensity 0 1
      set total-targeted-campaign-received total-targeted-campaign-received + 1

  ]

  ;; **Step 3: Agents with High Betweenness Centrality**
  ask max-n-of num-interventions target-agents [centrality-interdependence] [
    set adopted-behavior? true
    set received-campaign-intervention? true
    let intensity centrality-interdependence
    set color palette:scale-scheme "Sequential" "Oranges" 5 intensity 0 1
      set total-targeted-campaign-received total-targeted-campaign-received + 1
  ]

  ;; **Step 4: Agents with High Closeness Centrality**
  ask max-n-of num-interventions target-agents [centrality-proximity] [
    set adopted-behavior? true
    set received-campaign-intervention? true
    let intensity centrality-proximity
    set color palette:scale-scheme "Sequential" "Oranges" 5 intensity 0 1
      set total-targeted-campaign-received total-targeted-campaign-received + 1
  ]

  ;print "Targeted campaign applied successfully to selected regions!"
] [
  print (word "No eligible agents found in regions " target-regions)
]
end

to targeted-campaign-automatic
  ;; Check if the targeted campaign is active before running
  if targeted-general-campaign [
    ;; Use fixed list of target regions (Plano Piloto, Jardim Botânico, Vicente Pires, Águas Claras, Taguatinga)
    let selected-regions [1 3 20 27 30]
    print (word "Launching targeted campaign in fixed regions: " selected-regions)
    targeted-campaign selected-regions
  ]
end

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Agent Interaction and Decision
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

to interact-with-neighbors
  ask people [
    let my-neighbors link-neighbors                                    ; Get the neighbors in the small-world network
;;  show (word "Agent " self " has " count my-neighbors " neighbors")  ; Debugging
    if any? my-neighbors [
    ;; Filter neighbors based on communication-bias condition
      let potential-neighbors filter [n ->
        (([communication-bias] of self) * random-float 1.0) > 0.4
      ] (sort my-neighbors)                                              ;Ensure the agentset is converted into a list

;    show (word "Agent " self " has " length potential-neighbors " potential neighbors")

      if length potential-neighbors > 0 [                                ; Corrected check for non-empty list
        let influential-neighbor one-of potential-neighbors              ; Select a valid neighbor
        let hom homophily self influential-neighbor                      ; Compute homophily
;      show (word "Homophily between " self " and " influential-neighbor " = " hom)

        if (random-float 1 < hom) [  ; Interaction based on homophily
;        show (word self " interacts with " influential-neighbor " with homophily " hom)
          decide-to-adopt   ; Call adoption decision process
        ]
      ]
    ]
  ]
end

to decide-to-adopt
  if not adopted-behavior? [
    let my-neighbors link-neighbors
    let total-weight sum [weight] of my-links
    let weighted-influence sum [weight] of my-links with [ [adopted-behavior?] of other-end ]

    if total-weight > 0 [
      ;; Using the logistic function to smooth the adoption process.
      ;; This ensures that behavior change does not happen abruptly but follows a logistic curve.
      ;; The function adjusts adoption probability based on social influence, resistance to change (threshold), and a smoothing factor.
      let adoption-probability logistic (weighted-influence / total-weight) 5 change-threshold

      if random-float 1 < adoption-probability [
        set adopted-behavior? true
        set adoption-tick ticks                                                        ; Records the tick of the first adoption
        let adoption-intensity (1 - change-threshold)                                  ; Higher threshold = lower adoption intensity
        set color palette:scale-scheme "Sequential" "Greens" 5 adoption-intensity 0 1
      ]
    ]
  ]
end

to-report homophily [agent1 agent2]
  ;; Normalization of differences
  let age-diff abs ([age] of agent1 - [age] of agent2) / 102
  let region-diff ifelse-value ([original-region] of agent1 = [original-region] of agent2) [0] [1]
  let water-diff abs ([consumption-rate-initial] of agent1 - [consumption-rate-initial] of agent2) / 1194
  let housing-diff ifelse-value ([housing] of agent1 = [housing] of agent2) [0] [1]
  let education-diff abs ([education] of agent1 - [education] of agent2) / 7
  let income-diff abs ([income] of agent1 - [income] of agent2) / 92117.14

  ;; Homophily calculation with weights
  let homophily-score 1 - (
    (0.3 * region-diff) +
    (0.2 * water-diff) +
    (0.15 * housing-diff) +      ;; Reduced from 0.2 to 0.15
    (0.15 * income-diff) +       ;; Reduced from 0.2 to 0.15
    (0.1 * education-diff) +
    (0.1 * age-diff)
  )
  report homophily-score
end

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Network Updates and Metrics
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

to update-agent-size
  let min-proximity min [centrality-proximity] of people
  let max-proximity max [centrality-proximity] of people
  let range-proximity (max-proximity - min-proximity)                ; Prevent division by zero

  ifelse range-proximity > 0 [                                       ; Apply normalization only if there's variation
    ask people [
      let normalized-proximity ((centrality-proximity - min-proximity) / range-proximity)
      set size 1.5 + (normalized-proximity * 3)                      ; Scale size from 1.5 to 4.5
    ]
  ] [
    ask people [ set size 1.5 ]                                      ; If no variation, keep default size
  ]
end

to rewire-links
  ;; Define the probability of rewiring
  let rewiring-probability 0.1

  ;; Iterate through all agents (people)
  ask people [
    ;; Check if the agent will rewire based on probability
    if random-float 1 < rewiring-probability [
      let old-link one-of my-links  ;; Select one existing link randomly
      if old-link != nobody [
        let old-neighbor [other-end] of old-link  ;; Identify the current neighbor
        ask old-link [ die ]  ;; Remove the old link

        ;; Update the neighbors list before creating a new connection
        update-neighbors-list

        ;; Find potential new neighbors who are not already linked
        let potential-new-neighbors other people with [not link-neighbor? myself]
        if any? potential-new-neighbors [
          ;; Select the agent with the highest homophily score
          let best-match max-one-of potential-new-neighbors [homophily self myself]
          if best-match != nobody [
            let hom-score homophily self best-match  ;; Compute homophily score
            create-edge-with best-match [
              set weight round (hom-score * 3 + 1)  ;; Assign weight based on homophily
            ]
          ]
        ]
      ]
    ]
  ]

  ;; Ensure the neighbors list is updated after all rewiring operations
  update-neighbors-list
end

to update-agent-colors
  ask people with [not received-campaign-intervention?] [                ; Prevents overwriting campaign colors
    if adopted-behavior? [
      let adoption-intensity (1 - change-threshold)
      set color palette:scale-scheme "Sequential" "Greens" 5 adoption-intensity 0 1
    ]
  ]
end

to apply-network-layout
  layout-spring people edges 0.2 5 1
end

to update-water-consumption
  if adopted-behavior? [
    if consumption-rate-final > 50 [
      set consumption-rate-final precision (consumption-rate-final - (0.1 * (consumption-rate-final - 50))) 2
    ]
  ]
end

to update-adoption-stats
  set total-adopted count people with [adopted-behavior? = true]
  set total-not-adopted count people with [adopted-behavior? = false]
end

to update-global-metrics
  set total-water-consumption sum [consumption-rate-final] of people
  set iteration-counter iteration-counter + 1

end


to calculate-network-metrics
  nw:set-context people edges  ;; Ensure network context is set

  ask people [
    set centrality-interdependence nw:betweenness-centrality              ; Measures how often a node acts as a bridge in the network
    set centrality-proximity nw:closeness-centrality                      ; Measures how close a node is to all other nodes in the network
    set centrality-degree count link-neighbors                            ; Measures the number of direct connections
    set centrality-eigenvector nw:eigenvector-centrality                  ; Measures the influence of an agent in the network
  ]
end

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Plotting procedures
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

to setup-plot
  ;; Configure the plot for behavior adoption tracking
  set-current-plot "Behavior"                                ;  Ensure it updates the right plot

  ;; Ensure pens exist in the interface (instead of creating temporary pens)
  set-current-plot-pen "Adopted"
  set-plot-pen-color green
  plot 0                                                     ; Start with an initial value

  set-current-plot-pen "Not Adopted"
  set-plot-pen-color red
  plot 0                                                     ; Start with an initial value
end

to update-plot
  set-current-plot "Behavior"

  ;; Update the count of adopted agents
  set-current-plot-pen "Adopted"
  plot count people with [adopted-behavior?] * 100 / count people

  ;; Update the count of non-adopted agents
  set-current-plot-pen "Not Adopted"
  plot count people with [not adopted-behavior?] * 100 / count people
end

to update-adoption-plot
  ;; Select the plot for adoption rates per region
  set-current-plot "Adoption by Region"

  ;; Clear the plot before redrawing values
  clear-plot

  ;; Iterate through each unique region to compute adoption rates
  foreach unique-regions [ region ->
    ;; Get all agents from the current region
    let agents-in-region people with [original-region = region]

    ;; Count the number of adopters in the region
    let adopters count agents-in-region with [adopted-behavior?]

    ;; Count the total number of agents in the region
    let total count agents-in-region

    ;; Compute the adoption rate (percentage)
    let adoption-rate ifelse-value (total > 0) [(adopters / total) * 100] [0]

    ;; Plot the adoption rate for the corresponding region
    plotxy region adoption-rate
  ]
end

to update-centrality-plot
  set-current-plot "Adoption by Centrality"
  clear-plot                                  ; Clears old data

  ;; Adds values to the bar chart
  set-current-plot-pen "High Betweenness"
  plotxy 1 rate-high-bet

  set-current-plot-pen "Low Betweenness"
  plotxy 2 rate-low-bet

  set-current-plot-pen "High Degree"
  plotxy 3 rate-high-deg

  set-current-plot-pen "Low Degree"
  plotxy 4 rate-low-deg

  set-current-plot-pen "High Eigenvector"
  plotxy 5 rate-high-eig

  set-current-plot-pen "Low Eigenvector"
  plotxy 6 rate-low-eig
end

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Utility Functions
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
to-report logistic [value sig t]
  ;; Logistic function to smooth transitions in adoption probability.
  ;; 'value' represents the input variable (e.g., social influence).
  ;; 'sig' is the steepness factor of the logistic curve.
  ;; 't' is the threshold that affects resistance to change.

 report 1 / (1 + e ^ (- sig * (value - t)))
end

to-report percentile [values p]
  ;; Sort values in ascending order
  let sorted-values sort values
  let index round ((p * (length sorted-values - 1)) + 1)

  ;; Ensure index is within bounds
  report item (max list 0 (min list (index - 1) (length sorted-values - 1))) sorted-values
end

to-report unique-regions
  ;; Collect unique origin regions from all agents
  report remove-duplicates [original-region] of people
end

to-report top-half-regions-by-consumption
  let regions unique-regions
  let region-consumption []
  foreach regions [ r ->
    let agents-in-region people with [original-region = r]
    let avg-consumption ifelse-value (any? agents-in-region) [
      mean [consumption-rate-initial] of agents-in-region
    ] [0]
    set region-consumption lput (list r avg-consumption) region-consumption
  ]
  ;; Ordenar e selecionar as top 50%
  set region-consumption sort-by [[pair1 pair2] -> last pair1 > last pair2] region-consumption
  report map first (sublist region-consumption 0 (length region-consumption / 2))
end

to compare-adoption-by-centrality
  ;; Defines the percentiles for each centrality metric
  let high-bet percentile [centrality-interdependence] of people 0.75
  let low-bet percentile [centrality-interdependence] of people 0.25

  let high-deg percentile [centrality-degree] of people 0.75
  let low-deg percentile [centrality-degree] of people 0.25

  let high-eig percentile [centrality-eigenvector] of people 0.75
  let low-eig percentile [centrality-eigenvector] of people 0.25

  ;; Calculates the adoption rate of each group
  let adopters-high-bet count people with [centrality-interdependence >= high-bet and adopted-behavior?]
  let total-high-bet count people with [centrality-interdependence >= high-bet]

  let adopters-low-bet count people with [centrality-interdependence <= low-bet and adopted-behavior?]
  let total-low-bet count people with [centrality-interdependence <= low-bet]

  let adopters-high-deg count people with [centrality-degree >= high-deg and adopted-behavior?]
  let total-high-deg count people with [centrality-degree >= high-deg]

  let adopters-low-deg count people with [centrality-degree <= low-deg and adopted-behavior?]
  let total-low-deg count people with [centrality-degree <= low-deg]

  let adopters-high-eig count people with [centrality-eigenvector >= high-eig and adopted-behavior?]
  let total-high-eig count people with [centrality-eigenvector >= high-eig]

  let adopters-low-eig count people with [centrality-eigenvector <= low-eig and adopted-behavior?]
  let total-low-eig count people with [centrality-eigenvector <= low-eig]

  ;; Calculates the percentages and defines the global variables
  set rate-high-bet ifelse-value (total-high-bet > 0) [(adopters-high-bet / total-high-bet) * 100] [0]
  set rate-low-bet ifelse-value (total-low-bet > 0) [(adopters-low-bet / total-low-bet) * 100] [0]

  set rate-high-deg ifelse-value (total-high-deg > 0) [(adopters-high-deg / total-high-deg) * 100] [0]
  set rate-low-deg ifelse-value (total-low-deg > 0) [(adopters-low-deg / total-low-deg) * 100] [0]

  set rate-high-eig ifelse-value (total-high-eig > 0) [(adopters-high-eig / total-high-eig) * 100] [0]
  set rate-low-eig ifelse-value (total-low-eig > 0) [(adopters-low-eig / total-low-eig) * 100] [0]
end

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Exporting Results
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

to export-results [sim-number final-ticks]
  if num-simulations = 1 [ set sim-number 1 ]
  let file-prefix ""
  if (not general-campaign and not targeted-general-campaign) [
    set file-prefix "No-campaign"
  ]
  if (general-campaign and not targeted-general-campaign) [
    set file-prefix "General-campaign"
  ]
  if (not general-campaign and targeted-general-campaign) [
    set file-prefix "Targeted-campaign"
  ]

  let file-name (word file-prefix "-run" sim-number "-ticks" final-ticks ".csv")
  file-open file-name
  file-print "iteration,ticks,id,region,age,income,education,housing,initial_consumption,final_consumption,adopted,adoption-tick,campaign_intervention,centrality_betweenness,centrality_closeness,centrality_degree,centrality_eigenvector"
  ask people [
    file-print (word sim-number ","final-ticks"," id "," original-region "," age "," income "," education "," housing "," consumption-rate-initial "," precision consumption-rate-final 2 "," adopted-behavior? "," adoption-tick "," received-campaign-intervention? "," centrality-interdependence "," centrality-proximity "," centrality-degree "," centrality-eigenvector)
  ]
  file-close
  print (word "Results exported to " file-name)
end


@#$#@#$#@
GRAPHICS-WINDOW
210
10
647
448
-1
-1
13.0
1
10
1
1
1
0
0
0
1
-16
16
-16
16
0
0
1
ticks
30.0

BUTTON
107
152
170
185
NIL
go
T
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
35
151
98
184
NIL
setup\n
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

PLOT
662
10
1074
160
Total Water Consumption
Time (Ticks)
Consumption
0.0
10.0
50.0
10000.0
true
false
"" ""
PENS
"default" 1.0 0 -13791810 true "" "plot total-water-consumption\n"

PLOT
663
164
1074
328
Adoption Rate
Time (Ticks)
% of Adopters
0.0
10.0
0.0
100.0
true
false
"" ""
PENS
"default" 1.0 0 -16777216 true "" "plot (count people with [adopted-behavior?] / count people) * 100\n"

MONITOR
1230
380
1369
425
update-adoption-stats
count people with [adopted-behavior?]
17
1
11

MONITOR
1230
429
1393
474
update-not-adoption-stats
count people with [not adopted-behavior?]
17
1
11

PLOT
661
333
1073
483
Behavior
NIL
NIL
0.0
100.0
0.0
100.0
true
true
"" ""
PENS
"Adopted" 1.0 0 -13840069 true "set-current-plot-pen \"Adopted\"\nset-plot-pen-color green\nplot 0\n" "plot count people with [adopted-behavior?] * 100 / count people\n"
"Not Adopted" 1.0 0 -2674135 true "set-current-plot-pen \"Not Adopted\"\nset-plot-pen-color red\nplot 0\n" "plot count people with [not adopted-behavior?] * 100 / count people\n"

TEXTBOX
1083
17
1233
524
1 - Plano Piloto\n2 - Gama\n3 - Taguatinga\n4 - Brazlândia\n5 - Sobradinho\n6 - Planaltina\n7 - Paranoá\n8 - Núcleo Bandeirante\n9 - Ceilândia\n10 - Guará\n11 - Cruzeiro\n12 - Samambaia\n13 - Santa Maria\n14 - São Sebastião\n15 - Recanto das Emas\n16 - Lago Sul\n17 - Riacho Fundo\n18 - Lago Norte\n19 - Candangolândia\n20 - Águas Claras\n21 - Riacho Fundo II\n22 - Sudoeste/Octogonal\n23 - Varjão\n24 - Park Way\n25 - SCIA (Setor Complementar de Indústria e Abastecimento)\n26 - Sobradinho II\n27 - Jardim Botânico\n28 - Itapoã\n29 - SIA (Setor de Indústria e Abastecimento)\n30 - Vicente Pires\n31 - Fercal\n32 - Sol Nascente/Pôr do Sol\n33 - Arniqueira
10
0.0
1

PLOT
1228
10
1527
215
Adoption by Region
Region
Adoption Rate %
1.0
33.0
0.0
100.0
true
false
"" ""
PENS
"default" 1.0 1 -955883 true "" "update-adoption-plot\n"

PLOT
1229
225
1529
375
Adoption by Centrality
Centrality Group
Adoption Rate %
1.0
6.0
0.0
100.0
true
false
"" ""
PENS
"High Betweenness" 1.0 1 -13628663 true "" "set-current-plot-pen \"High Betweenness\" plot rate-high-bet"
"Low Betweenness" 1.0 1 -1604481 true "" "set-current-plot-pen \"Low Betweenness\" plot rate-low-bet"
"High Degree" 1.0 1 -15575016 true "" "set-current-plot-pen \"High Degree\" plot rate-high-deg"
"Low Degree" 1.0 1 -8330359 true "" "set-current-plot-pen \"Low Degree\" plot rate-low-deg"
"High Eigenvector" 1.0 1 -15390905 true "" "set-current-plot-pen \"High Eigenvector\" plot rate-high-eig"
"Low Eigenvector" 1.0 1 -8020277 true "" "set-current-plot-pen \"Low Eigenvector\" plot rate-low-eig"

SLIDER
19
108
191
141
num-simulations
num-simulations
1
50
50.0
1
1
NIL
HORIZONTAL

CHOOSER
19
55
165
100
auto-run-scenario
auto-run-scenario
"no-campaign" "general-campaign" "targeted-campaign"
2

@#$#@#$#@
## WHAT IS IT?

This NetLogo model simulates the diffusion of water conservation behavior within an empirical social network representing residents of the Federal District of Brazil.

Agents are characterized by sociodemographic attributes, residential location, water consumption patterns, and behavioral traits that influence their susceptibility to adopting water-saving practices. Social interactions are shaped by homophily, meaning that individuals with similar characteristics are more likely to influence one another.

The model evaluates how water conservation behavior spreads through social influence under three intervention scenarios: no campaign, general campaign, and targeted campaign. Campaign strategies rely on network centrality measures to identify influential individuals and assess their role in accelerating behavioral diffusion.

During the simulation, agents interact with their neighbors, update their water consumption behavior, and may reconfigure social connections through homophily-based rewiring. The model computes network metrics, monitors adoption dynamics, and exports simulation outputs for external statistical analysis.

## HOW IT WORKS

The model begins by loading agent attributes and social connections from CSV files. Agents are initialized with sociodemographic characteristics, including age, income, education level, housing type, Administrative Region, and household water consumption. Each agent is also assigned behavioral parameters representing resistance to change and communication selectivity.

The simulation operates on an empirical social network derived from real-world data from the Federal District of Brazil. Social ties are weighted to represent the strength of interpersonal influence, and network centrality measures—including degree, closeness, betweenness, and eigenvector centrality—are calculated to identify influential individuals within the network.

At each simulation step, agents interact with neighboring agents and evaluate whether to adopt a rational water consumption behavior. The adoption process is driven by three complementary mechanisms:

* **Homophily** – Agents are more likely to interact with socially similar individuals, based on age, income, education, housing type, Administrative Region, and water consumption characteristics.
* **Social Influence** – Adoption becomes more likely as the proportion and cumulative influence of adopting neighbors increase.
* **Individual Resistance** – Each agent possesses a change threshold that determines its susceptibility to behavioral change.

Behavioral adoption is represented through a logistic decision function that combines social influence and individual resistance. This mechanism is inspired by theories of complex contagion, where repeated exposure to adopting peers increases the likelihood of behavioral change.

Three intervention scenarios can be simulated:

* **No Campaign** – Behavioral change emerges exclusively through endogenous social interactions.
* **General Campaign** – Highly central agents throughout the network are activated at the beginning of the simulation to accelerate diffusion.
* **Targeted Campaign** – Highly central agents located in five strategically selected Administrative Regions are activated to maximize regional and network-wide influence.

Agents that adopt the behavior progressively reduce their water consumption toward a predefined sustainable threshold. In parallel, the network evolves through a homophily-based rewiring mechanism, allowing agents to replace existing social ties with more socially similar contacts.

Throughout the simulation, the model records adoption dynamics, water consumption patterns, regional diffusion processes, and centrality-based effects. The simulation ends when either all agents have adopted the behavior or a maximum of 100 ticks is reached. Results are automatically exported as CSV files for external statistical and network analysis. 

## HOW TO USE IT

### 1. Select a Scenario

Use the **auto-run-scenario** chooser to select one of the available intervention strategies:

* **no-campaign** – behavioral diffusion occurs only through social interactions.
* **general-campaign** – influential agents throughout the network receive the intervention.
* **targeted-campaign** – influential agents located in selected Administrative Regions receive the intervention.

### 2. Define the Number of Simulations

Use the **num-simulations** slider to specify how many independent simulation runs will be executed.

* A value of **1** runs a single simulation.
* Values greater than **1** automatically execute multiple replications and export the results of each run.

### 3. Initialize the Model

Click the **setup** button.

During initialization, the model:

* Loads agent and network data from the input CSV files.
* Creates the social network.
* Calculates network centrality measures.
* Selects the initial adopters.
* Applies the selected campaign configuration.
* Displays the network in the main view.

### 4. Run the Simulation

Click the **go** button.

During execution:

* Agents interact with their neighbors.
* Behavioral adoption spreads through the network.
* Water consumption is progressively reduced among adopters.
* Social connections may be rewired according to homophily.
* Network and adoption statistics are continuously updated.

### 5. Monitor the Outputs

The interface displays several indicators:

* **Network View** – visual representation of agents and social connections.
* **Total Water Consumption** – evolution of aggregate water consumption.
* **Adoption Rate** – percentage of agents that have adopted the behavior.
* **Behavior** – proportion of adopters and non-adopters over time.
* **Adoption by Region** – adoption rates for each Administrative Region.
* **Adoption by Centrality** – adoption rates according to centrality groups.

The list displayed beside the plots identifies the 33 Administrative Regions represented in the model.

### 6. End of Simulation

The simulation automatically stops when:

* All agents have adopted the behavior, or
* 100 ticks have been reached.

Results are automatically exported as CSV files containing agent attributes, adoption outcomes, water consumption indicators, campaign participation, and network centrality measures.



## THINGS TO NOTICE

* **Adoption Dynamics** – Observe how the proportion of adopters evolves over time and how quickly the population converges toward widespread behavioral adoption.

* **Role of Central Agents** – Compare adoption rates among agents with different levels of network centrality and examine how influential individuals contribute to the diffusion process.

* **Effects of Homophily** – Observe how similarities in sociodemographic characteristics influence social interactions, network evolution, and behavioral adoption.

* **Campaign Performance** – Compare the speed and extent of diffusion under different intervention strategies and assess how campaign design affects collective outcomes.

* **Water Consumption Reduction** – Monitor how behavioral adoption translates into changes in individual and aggregate water consumption.

* **Regional Diffusion Patterns** – Examine differences in adoption dynamics across Administrative Regions and identify potential spillover effects beyond initially targeted areas.

* **Network Evolution** – Observe how homophily-based rewiring modifies the network structure over time and influences diffusion pathways.

* **Cascade Effects** – Pay attention to whether early adoption among highly connected agents triggers broader diffusion among less central and peripheral agents.

* **Emergent Behavior** – Notice that large-scale adoption patterns are not explicitly programmed but emerge from local interactions between agents.  


## THINGS TO TRY


* **Increase resistance to change** – Modify the mean value of the change threshold and observe how behavioral diffusion slows down or accelerates.

* **Modify communication bias** – Explore how greater or lower selectivity in social interactions affects the speed and reach of diffusion.

* **Change the rewiring probability** – Evaluate how different levels of network adaptation influence adoption dynamics and network structure.

* **Analyze regional effects** – Compare adoption patterns across Administrative Regions and investigate whether some regions consistently adopt earlier than others.

* **Examine centrality effects** – Compare adoption among highly central and peripheral agents to assess the role of influential individuals in the diffusion process.

* **Run multiple replications** – Increase the number of simulations and compare the variability of outcomes across independent runs.

* **Export and analyze the results** – Use R, Python, or Gephi to investigate diffusion pathways, adoption timing, and network characteristics in greater detail. 
 

## EXTENDING THE MODEL

* **Incorporate psychological factors** – Introduce attitudes, environmental awareness, perceived social norms, or risk perception as additional determinants of adoption.

* **Model heterogeneous campaign messages** – Allow campaign effectiveness to vary according to message framing, communication channels, or audience characteristics.

* **Introduce dynamic water scarcity conditions** – Simulate drought periods, supply restrictions, or seasonal variations that influence individual behavior.

* **Integrate policy scenarios** – Combine awareness campaigns with economic incentives, pricing policies, water restrictions, or technological adoption measures. 
  

## NETLOGO FEATURES

This model makes use of several NetLogo extensions and capabilities:

* **Network Analysis (`nw`)** – Calculates degree, closeness, betweenness, and eigenvector centrality measures and supports network-based analyses.

* **CSV Data Integration (`csv`)** – Imports empirical agent and network data and exports simulation results for external analysis.

* **Data Structures (`table`)** – Uses hash tables to efficiently manage agent identifiers and network connections.

* **Dynamic Network Rewiring** – Simulates the evolution of social connections through homophily-based link reorganization.

* **Interactive Visualization** – Displays agents and social ties using dynamic colors and sizes that reflect behavioral states and network characteristics.

* **Batch Experiments** – Supports multiple simulation replications through automated execution and result export.

* **Real-Time Monitoring** – Provides live visualization of adoption dynamics, regional diffusion patterns, centrality effects, and water consumption indicators.  


## RELATED MODELS

This model is related to several classes of agent-based and network diffusion models, including:

* **Diffusion of Innovations Models** – Simulations that examine how new behaviors, practices, or technologies spread through social systems.

* **Complex Contagion Models** – Models in which behavioral adoption depends on social reinforcement from multiple contacts rather than single exposures.

* **Epidemiological Network Models** – Disease transmission models that share similar diffusion mechanisms but focus on biological contagion rather than behavioral change.

* **Homophily-Based Network Models** – Models that explore how similarity influences social interactions, network formation, and information diffusion.

* **Small-World Network Models** – Simulations inspired by Watts and Strogatz's framework, emphasizing local clustering and short path lengths.

* **Environmental Behavior Models** – Agent-based models designed to study the adoption of sustainable and pro-environmental behaviors.  

## CREDITS AND REFERENCES

This model was developed as part of doctoral research conducted at the Université de Montréal.

### Theoretical and Methodological Foundations

The model integrates concepts from:

* Agent-Based Modeling (Epstein & Axtell, 1996)
* Diffusion of Innovations (Rogers, 2003)
* Theory of Planned Behavior (Ajzen, 1991)
* Complex Contagion (Centola, 2010; 2018)
* Small-World Networks (Watts & Strogatz, 1998)
* Homophily Theory (McPherson, Smith-Lovin & Cook, 2001)
* Social Network Analysis (Easley & Kleinberg, 2010)

### Models That Inspired This Work

The design of this model was partially inspired by:

Araujo, E., Ferro, M., & Silva, G. (2020).

*Disconnecting for the Good: A Network-Oriented Model for Social Contagion of Opinions and Social Network Interventions to Increase Adherence to Social Distancing.*

The model provided important conceptual inspiration regarding:

* Opinion and behavior diffusion through social networks;
* Homophily-based social influence mechanisms;
* Network-oriented intervention strategies;
* The use of centrality measures to identify influential agents;
* Evaluation of targeted diffusion campaigns in complex social networks.

### Main Data Sources

* ADASA – Water consumption data from the Federal District of Brazil.
* PDAD/CODEPLAN – Sociodemographic data used to characterize the agent population.

### Authors

Andrea Lousada  
Laboratory of Environmental Geosimulation (LEDGE)  
Department of Geography  
Université de Montréal

Liliana Perez  
Laboratory of Environmental Geosimulation (LEDGE)  
Department of Geography  
Université de Montréal
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

airplane
true
0
Polygon -7500403 true true 150 0 135 15 120 60 120 105 15 165 15 195 120 180 135 240 105 270 120 285 150 270 180 285 210 270 165 240 180 180 285 195 285 165 180 105 180 60 165 15

arrow
true
0
Polygon -7500403 true true 150 0 0 150 105 150 105 293 195 293 195 150 300 150

box
false
0
Polygon -7500403 true true 150 285 285 225 285 75 150 135
Polygon -7500403 true true 150 135 15 75 150 15 285 75
Polygon -7500403 true true 15 75 15 225 150 285 150 135
Line -16777216 false 150 285 150 135
Line -16777216 false 150 135 15 75
Line -16777216 false 150 135 285 75

bug
true
0
Circle -7500403 true true 96 182 108
Circle -7500403 true true 110 127 80
Circle -7500403 true true 110 75 80
Line -7500403 true 150 100 80 30
Line -7500403 true 150 100 220 30

butterfly
true
0
Polygon -7500403 true true 150 165 209 199 225 225 225 255 195 270 165 255 150 240
Polygon -7500403 true true 150 165 89 198 75 225 75 255 105 270 135 255 150 240
Polygon -7500403 true true 139 148 100 105 55 90 25 90 10 105 10 135 25 180 40 195 85 194 139 163
Polygon -7500403 true true 162 150 200 105 245 90 275 90 290 105 290 135 275 180 260 195 215 195 162 165
Polygon -16777216 true false 150 255 135 225 120 150 135 120 150 105 165 120 180 150 165 225
Circle -16777216 true false 135 90 30
Line -16777216 false 150 105 195 60
Line -16777216 false 150 105 105 60

car
false
0
Polygon -7500403 true true 300 180 279 164 261 144 240 135 226 132 213 106 203 84 185 63 159 50 135 50 75 60 0 150 0 165 0 225 300 225 300 180
Circle -16777216 true false 180 180 90
Circle -16777216 true false 30 180 90
Polygon -16777216 true false 162 80 132 78 134 135 209 135 194 105 189 96 180 89
Circle -7500403 true true 47 195 58
Circle -7500403 true true 195 195 58

circle
false
0
Circle -7500403 true true 0 0 300

circle 2
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240

cow
false
0
Polygon -7500403 true true 200 193 197 249 179 249 177 196 166 187 140 189 93 191 78 179 72 211 49 209 48 181 37 149 25 120 25 89 45 72 103 84 179 75 198 76 252 64 272 81 293 103 285 121 255 121 242 118 224 167
Polygon -7500403 true true 73 210 86 251 62 249 48 208
Polygon -7500403 true true 25 114 16 195 9 204 23 213 25 200 39 123

cylinder
false
0
Circle -7500403 true true 0 0 300

dot
false
0
Circle -7500403 true true 90 90 120

face happy
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 255 90 239 62 213 47 191 67 179 90 203 109 218 150 225 192 218 210 203 227 181 251 194 236 217 212 240

face neutral
false
0
Circle -7500403 true true 8 7 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Rectangle -16777216 true false 60 195 240 225

face sad
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 168 90 184 62 210 47 232 67 244 90 220 109 205 150 198 192 205 210 220 227 242 251 229 236 206 212 183

fish
false
0
Polygon -1 true false 44 131 21 87 15 86 0 120 15 150 0 180 13 214 20 212 45 166
Polygon -1 true false 135 195 119 235 95 218 76 210 46 204 60 165
Polygon -1 true false 75 45 83 77 71 103 86 114 166 78 135 60
Polygon -7500403 true true 30 136 151 77 226 81 280 119 292 146 292 160 287 170 270 195 195 210 151 212 30 166
Circle -16777216 true false 215 106 30

flag
false
0
Rectangle -7500403 true true 60 15 75 300
Polygon -7500403 true true 90 150 270 90 90 30
Line -7500403 true 75 135 90 135
Line -7500403 true 75 45 90 45

flower
false
0
Polygon -10899396 true false 135 120 165 165 180 210 180 240 150 300 165 300 195 240 195 195 165 135
Circle -7500403 true true 85 132 38
Circle -7500403 true true 130 147 38
Circle -7500403 true true 192 85 38
Circle -7500403 true true 85 40 38
Circle -7500403 true true 177 40 38
Circle -7500403 true true 177 132 38
Circle -7500403 true true 70 85 38
Circle -7500403 true true 130 25 38
Circle -7500403 true true 96 51 108
Circle -16777216 true false 113 68 74
Polygon -10899396 true false 189 233 219 188 249 173 279 188 234 218
Polygon -10899396 true false 180 255 150 210 105 210 75 240 135 240

house
false
0
Rectangle -7500403 true true 45 120 255 285
Rectangle -16777216 true false 120 210 180 285
Polygon -7500403 true true 15 120 150 15 285 120
Line -16777216 false 30 120 270 120

leaf
false
0
Polygon -7500403 true true 150 210 135 195 120 210 60 210 30 195 60 180 60 165 15 135 30 120 15 105 40 104 45 90 60 90 90 105 105 120 120 120 105 60 120 60 135 30 150 15 165 30 180 60 195 60 180 120 195 120 210 105 240 90 255 90 263 104 285 105 270 120 285 135 240 165 240 180 270 195 240 210 180 210 165 195
Polygon -7500403 true true 135 195 135 240 120 255 105 255 105 285 135 285 165 240 165 195

line
true
0
Line -7500403 true 150 0 150 300

line half
true
0
Line -7500403 true 150 0 150 150

pentagon
false
0
Polygon -7500403 true true 150 15 15 120 60 285 240 285 285 120

person
false
0
Circle -7500403 true true 110 5 80
Polygon -7500403 true true 105 90 120 195 90 285 105 300 135 300 150 225 165 300 195 300 210 285 180 195 195 90
Rectangle -7500403 true true 127 79 172 94
Polygon -7500403 true true 195 90 240 150 225 180 165 105
Polygon -7500403 true true 105 90 60 150 75 180 135 105

plant
false
0
Rectangle -7500403 true true 135 90 165 300
Polygon -7500403 true true 135 255 90 210 45 195 75 255 135 285
Polygon -7500403 true true 165 255 210 210 255 195 225 255 165 285
Polygon -7500403 true true 135 180 90 135 45 120 75 180 135 210
Polygon -7500403 true true 165 180 165 210 225 180 255 120 210 135
Polygon -7500403 true true 135 105 90 60 45 45 75 105 135 135
Polygon -7500403 true true 165 105 165 135 225 105 255 45 210 60
Polygon -7500403 true true 135 90 120 45 150 15 180 45 165 90

sheep
false
15
Circle -1 true true 203 65 88
Circle -1 true true 70 65 162
Circle -1 true true 150 105 120
Polygon -7500403 true false 218 120 240 165 255 165 278 120
Circle -7500403 true false 214 72 67
Rectangle -1 true true 164 223 179 298
Polygon -1 true true 45 285 30 285 30 240 15 195 45 210
Circle -1 true true 3 83 150
Rectangle -1 true true 65 221 80 296
Polygon -1 true true 195 285 210 285 210 240 240 210 195 210
Polygon -7500403 true false 276 85 285 105 302 99 294 83
Polygon -7500403 true false 219 85 210 105 193 99 201 83

square
false
0
Rectangle -7500403 true true 30 30 270 270

square 2
false
0
Rectangle -7500403 true true 30 30 270 270
Rectangle -16777216 true false 60 60 240 240

star
false
0
Polygon -7500403 true true 151 1 185 108 298 108 207 175 242 282 151 216 59 282 94 175 3 108 116 108

target
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240
Circle -7500403 true true 60 60 180
Circle -16777216 true false 90 90 120
Circle -7500403 true true 120 120 60

tree
false
0
Circle -7500403 true true 118 3 94
Rectangle -6459832 true false 120 195 180 300
Circle -7500403 true true 65 21 108
Circle -7500403 true true 116 41 127
Circle -7500403 true true 45 90 120
Circle -7500403 true true 104 74 152

triangle
false
0
Polygon -7500403 true true 150 30 15 255 285 255

triangle 2
false
0
Polygon -7500403 true true 150 30 15 255 285 255
Polygon -16777216 true false 151 99 225 223 75 224

truck
false
0
Rectangle -7500403 true true 4 45 195 187
Polygon -7500403 true true 296 193 296 150 259 134 244 104 208 104 207 194
Rectangle -1 true false 195 60 195 105
Polygon -16777216 true false 238 112 252 141 219 141 218 112
Circle -16777216 true false 234 174 42
Rectangle -7500403 true true 181 185 214 194
Circle -16777216 true false 144 174 42
Circle -16777216 true false 24 174 42
Circle -7500403 false true 24 174 42
Circle -7500403 false true 144 174 42
Circle -7500403 false true 234 174 42

turtle
true
0
Polygon -10899396 true false 215 204 240 233 246 254 228 266 215 252 193 210
Polygon -10899396 true false 195 90 225 75 245 75 260 89 269 108 261 124 240 105 225 105 210 105
Polygon -10899396 true false 105 90 75 75 55 75 40 89 31 108 39 124 60 105 75 105 90 105
Polygon -10899396 true false 132 85 134 64 107 51 108 17 150 2 192 18 192 52 169 65 172 87
Polygon -10899396 true false 85 204 60 233 54 254 72 266 85 252 107 210
Polygon -7500403 true true 119 75 179 75 209 101 224 135 220 225 175 261 128 261 81 224 74 135 88 99

wheel
false
0
Circle -7500403 true true 3 3 294
Circle -16777216 true false 30 30 240
Line -7500403 true 150 285 150 15
Line -7500403 true 15 150 285 150
Circle -7500403 true true 120 120 60
Line -7500403 true 216 40 79 269
Line -7500403 true 40 84 269 221
Line -7500403 true 40 216 269 79
Line -7500403 true 84 40 221 269

wolf
false
0
Polygon -16777216 true false 253 133 245 131 245 133
Polygon -7500403 true true 2 194 13 197 30 191 38 193 38 205 20 226 20 257 27 265 38 266 40 260 31 253 31 230 60 206 68 198 75 209 66 228 65 243 82 261 84 268 100 267 103 261 77 239 79 231 100 207 98 196 119 201 143 202 160 195 166 210 172 213 173 238 167 251 160 248 154 265 169 264 178 247 186 240 198 260 200 271 217 271 219 262 207 258 195 230 192 198 210 184 227 164 242 144 259 145 284 151 277 141 293 140 299 134 297 127 273 119 270 105
Polygon -7500403 true true -1 195 14 180 36 166 40 153 53 140 82 131 134 133 159 126 188 115 227 108 236 102 238 98 268 86 269 92 281 87 269 103 269 113

x
false
0
Polygon -7500403 true true 270 75 225 30 30 225 75 270
Polygon -7500403 true true 30 75 75 30 270 225 225 270
@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
default
0.0
-0.2 0 0.0 1.0
0.0 1 1.0 0.0
0.2 0 0.0 1.0
link direction
true
0
Line -7500403 true 150 150 90 180
Line -7500403 true 150 150 210 180
@#$#@#$#@
0
@#$#@#$#@
