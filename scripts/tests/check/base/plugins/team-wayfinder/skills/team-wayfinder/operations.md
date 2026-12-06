# Team wayfinding operations

- `ticket`: a ticket.
- `person`: a tracker identity.

## Get the run's tracker identity

Inputs: none
Returns: the run's tracker identity.
Intent: know who runs the skill.

## Assign a person

Inputs: ticket, person
Changes: `person` becomes the ticket's one Assignee.
Intent: hand a ticket on.

## Read a ticket's `role:` labels

Inputs: ticket
Returns: the ticket's `role:` labels.
Intent: know the ticket's Role.
