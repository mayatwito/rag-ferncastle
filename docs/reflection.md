# Reflection

T12 was the hardest case because one pickup covered three product lines with different fees and eligibility.
The first trace showed that the model retrieved the final-sale rule and the clearance flag but still credited the rug, overstating the refund by $119.
In contrast, T14 missed the contact section during retrieval, and T5 answered without reading the customer's orders.
I moved eligibility and arithmetic into Python and used the verified breakdown directly after a later run calculated the correct refund but returned a generic error.
The targeted run then showed the $480.65 refund, with one pickup fee and no credit for the rug.
Before serving real customers, I would bind each session to an authenticated account on the server and send ambiguous requests to a human agent.
