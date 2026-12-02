// ============================================================
// Froggy quests
// Each NPC has ONE entry knot (piggy, grandpa, rabbit). Godot calls
//   start_dialogue("piggy", {"has_gems": true})
// and the entry knot decides which conversation to play based on state.
//
// Tags used by the Godot script:
//   # quest: id      accepts a quest
//   # give: item     (you wire this up in _handle_tags)
//   # pause: 1.5     wait after the line
//   # check: 2 2     skill check, result in check_passed
//
// Lines marked TODO are placeholders for parts that were unfinished
// in the design doc.
// ============================================================

// ---------- State that persists between conversations ----------
VAR Contract = false
VAR GoodTermsRabbit = false
VAR NuetralTermsRabbit = false
VAR BadTermsRabbit = false
VAR Carrots = false

VAR intro_done = false
VAR gems_returned = false
VAR talked_to_grandpa = false
VAR declined_offer = false
VAR grandpa_quest_accepted = false
VAR carrots_returned = false
VAR fish_accepted = false
VAR harvest_accepted = false
VAR aa_accepted = false
VAR fish = 0
VAR crops = 0

// checks for if the quest is completed
VAR grandpa_1_done = false
VAR grandpa_active = false
VAR piggy_1_done = false
VAR rabbit_1_done = false
VAR fish_done = false
VAR crops_done = false
VAR aa_done = false

// ---------- Set from Godot before each conversation ----------
VAR has_gems = false

// ---------- Used by the dialogue manager ----------
VAR success = false
VAR check_passed = false

-> DONE


// ============================================================
// PIGGY
// ============================================================
=== piggy ===
{ not intro_done:
    -> piggy_intro
}
{ gems_returned:
    -> piggy_idle
}
{ has_gems:
    -> piggy_reward
}
{ piggy_1_done == false:
    -> piggy_reminder
}

=== piggy_intro ===
Piggy: Hey there pal! It seems like you dozed off there for a second. Do you know where you are?
* [Of course I do!]
    Piggy: That's great!
* [I'm not sure]
    Piggy: Oh that's okay! You'll learn soon enough!
* [I'm on a floating rock drifting through space]
    Piggy: I don't know what that means!
-
Piggy: Do you mind helping me get something? I left my sack of gems behind Grandpa Piggy's barn. It's the (TODO: description) over (TODO: direction).
* [Of course!]
-
~ intro_done = true
// TASK: Recover Piggy's Wallet from the Barn. REWARD: 100 currency.
Piggy: Well that's darn great! Get it for me and I can get you a reward! # quest: piggy_gems
-> DONE

=== piggy_reminder ===
// TODO: placeholder
Piggy: Did you find my sack of gems yet? It should be behind Grandpa Piggy's barn.
-> DONE

=== piggy_reward ===
~ gems_returned = true
~ piggy_1_done = true
Piggy: Thank you! # give: reward_100
-> DONE

=== piggy_idle ===
// TODO: placeholder
Piggy: Thanks again for the help, pal!
-> DONE

== piggy_grab_gems
// Dialogue for when you grab the gems

Player: Ahh! Here they are!
->DONE

// ============================================================
// GRANDPA PIGGY
// ============================================================
=== grandpa ===
{ not gems_returned:
    -> grandpa_chat
}
{ not grandpa_quest_accepted:
    -> grandpa_offer
}
{ not carrots_returned:
    -> grandpa_carrots_check
}
{ grandpa_active:
    -> grandpa_idle_during_quest
}
{   grandpa_1_done: 
    
    -> grandpa_idle_general
    

}

// First interaction and during the intro quest
=== grandpa_chat ===
Grandpa Piggy: Well hey there! You're a hale and hearty lookin' Frog!
~ talked_to_grandpa = true
- (chat)
* {not has_gems} [I'm looking for a sack of gems, have you seen it?]
    Grandpa Piggy: Oh, I think I saw them by the well! Or mabye the back porch? Either or.
    -> chat
* {has_gems} [I came by to get something]
    Grandpa Piggy: Okay! Did you find it?
    Player: Yes.
    Grandpa Piggy: Well that's good!
    -> chat
* [How do you know Piggy?]
    Grandpa Piggy: They're my grandkid! Always were a bit forgetful though.
    -> chat
+ {chat > 2} [I have to go]
    Grandpa Piggy: Well I hope to see you again!
    -> DONE

// Quest offer (after the intro quest is finished)
=== grandpa_offer ===
{ declined_offer:
    Grandpa Piggy: Howdy! You ready to help an old man out?
    -> grandpa_offer_choice
}
{ talked_to_grandpa:
    Grandpa Piggy: Hey there again! You mind helping me out with something?
    -> grandpa_offer_choice
}
Grandpa Piggy: Hi there! You're a hale and hearty lookin' fellow!
* [You're Piggy's Grandpa right?]
    Grandpa Piggy: Sure am! Since you know Piggy so well, you mind helping me?
    -> grandpa_offer_choice

=== grandpa_offer_choice ===
* [Yeah, sure.]
    -> grandpa_first
* [I can't right now]
    ~ declined_offer = true
    Grandpa Piggy: Well that's a shame!
    -> DONE

=== grandpa_first ===
~ grandpa_active = true
Grandpa Piggy: That's great. Recently there's been some problems keeping my carrots intact. The dang Rabbit that lives at the (TODO: location) is stealing them I think. I need you to go and talk to him! I don't want no trouble and I'm too old myself to make the trek.
- (rab)
* [What makes you think he's stealing them?]
    Grandpa Piggy: I see his damn sillouette out my window at night, it sure seems obvious.
    -> rab
* [What do you want me to tell him?]
    Grandpa Piggy: Tell him to stop for goodness sake!
    -> rab
* {rab >= 3} [Okay, sure thing]
    ~ grandpa_quest_accepted = true
    Player: I'll do my best.
    Grandpa Piggy: Thank you kind sir! # quest: grandpa_carrots
    -> DONE

// Returning to Grandpa after meeting the Rabbit
=== grandpa_carrots_check ===
Grandpa Piggy: Howdy! Did you get my carrots?
+ {Carrots} [Yes Sir! Here you go.]
    ~ Carrots = false
    ~ carrots_returned = true
    Grandpa Piggy: Why thank you Frog! Tell me, did he give you a hard time?
    -> grandpa_debrief
+ {Contract} [Mr. Rabbit told me about your guys' contract]
    -> grandpa_contract
+ [Not yet.]
    Grandpa Piggy: Well you better get a move on!
    -> DONE

=== grandpa_debrief ===
* {BadTermsRabbit} [I had to convince him a bit. He's not exactly happy.]
    Grandpa Piggy: Oh well, hopefully I won't see him again over here. It really is scary seeing that guy outside my window at night.
    
* {Contract and BadTermsRabbit} [He definitely wasn't happy about giving them over. He mentioned something about a contract also?]
    Grandpa Piggy: HA! We agreed that I would give him seeds for carrots, not carrots themselves. I tried giving them to him and he refused! Not my fault he can't read!
    
* {NuetralTermsRabbit} [I promised to help him out and he gave them to me]
    Grandpa Piggy: Well that's just great! Thanks again for getting them to me. 
-
~ grandpa_1_done = true
~ grandpa_active = false
->DONE

=== grandpa_contract ===
Grandpa Piggy: Contract? Ooh! You want to hear somethin funny? I said that I would give him carrot SEEDS for fixin my wagon. I tried explaining that to him when he came up all aggitated talkin bout some "You said you would give me more than this" yada, yada. He can't read I guess!
*[I didn't realize]
    Grandpa Piggy: It's okay! Don't let him get in your head. 
*[You should have made it clearer]
    Grandpa Piggy: How else am I supposed to say the word "seeds"? 
-

Grandpa Piggy: Anyhow, did you get my carrots back? 

*{Carrots}[Keep the carrots]
    Player: You know, I actually didn't. 
    Grandpa Piggy: So you came back to chitchat? Or he didn't give them to you? 
    **[I don't feel like giving them back after what you told me]
        Grandpa Piggy: Can't show no damn respect to someone older than you can you? Mabye you can make it up sometime. See ya!
    **[I just couldn't get them, thought I'd let you know]
        Grandpa Piggy: Well, that's unfortunate. I'll see you again sometime! 
    --
*{Carrots}[Give back the carrots]
Player: Yeah, here you go. 
    ~ Carrots = false
    ~ carrots_returned = true
    Grandpa Piggy: Thank you sir! You're one of the good ones for sure! Come back anytime. 
*{!Carrots}[No, I didn't]
Player: He didn't give them to me. I don't think it's a bad thing after what you told me. 
Grandpa Piggy: You kids are all the same!
Player: I'm 43. 

-
~ grandpa_1_done = true
~ grandpa_active = false
-> DONE

=== grandpa_idle_during_quest ===
// TODO: placeholder
Grandpa Piggy: Thanks again for the help, Frog!
-> DONE


// ============================================================
// RABBIT
// ============================================================
=== rabbit ===
{ not grandpa_quest_accepted:
    // TODO: placeholder
    Rabbit: Greetings, Frog. Unfortunately I'm busy right now, come back later. 
    -> DONE
}
{ (GoodTermsRabbit or BadTermsRabbit or NuetralTermsRabbit) && !grandpa_1_done && !rabbit_1_done:
    -> rabbit_after
}
{ (!grandpa_1_done):
    -> rabbit_first
}
{ grandpa_1_done: 
    ->rabbit_conclusion

}

== grandpa_idle_general
Grandpa Piggy: Hey Frog, how's it hanging? 

*[It's going pretty good]
    Grandpa Piggy: That's great! If you don't mind, I'm contemplating right now, but have a good one!
*[I'm still a little unsure how I got here]
    Grandpa Piggy: Well when a daddy frog and a mommy frog love eachother very much...HA! I'm joking.
*[I can feel the static engulfing me]
    Grandpa Piggy: That's a weird thing to say!
-
->DONE

=== rabbit_first ===
Rabbit: Greetings, Frog. What brings your business here?
- (convo)
* [The Elder Pig said you've been stealing his Carrots. Care to explain?]
    Rabbit: I've done no such thing! Crazy old man only believs in Stereotypes.
    Player: Well, he didn't make the accusation out of nowhere.
    Rabbit: What do you mean?
    -> convo
* [I think you know.]
    Rabbit: I really don't.
    -> convo
* {convo > 1} [Tell me why you've been outside Grandpa Piggy's window at night.]
    Rabbit: Whoah now! How did he see me?
    Player: Your sillouette is pretty obvious.
    Rabbit: Is it? What makes you the judge?
    -> rabbit_explain
* [I know you stole his carrots! Give them over!]
    Rabbit: What?! I didn't steal shit!
    -> rabbit_demand

=== rabbit_explain ===
* [Listen, I'm only going off of hearsay, but I'd like to know more about what is going on.]
    Rabbit: You know, I really haven't stolen anything! He signed a contract with me a few months ago to sell me some carrots in return for fixing his wagon. As soon as I finished, he acted like we never signed anything!
    * * [Believe Rabbit]
        Player: That seems believable, the problem is that I can't verify that. Where is the contract?
        Rabbit: I don't know! I think he kept it. Fucker could've thrown it out for all I know though.
        Player: Okay, I'll ask him about it. Take care.
        Rabbit: Tell me what he says!
        ~ GoodTermsRabbit = true
        ~ Contract = true
        -> DONE
    * * [Don't believe Rabbit]
        Player: Listen, I just can't get behind that. Even if you are telling the truth, I would rather he just get his carrots back and you guys ignore eachother.
        Rabbit: Fine, but just know I'm not doing shit for you.
        You receive the carrots. # give: carrots
        ~ BadTermsRabbit = true
        ~ Carrots = true
        ~ Contract = true
        -> DONE

=== rabbit_demand ===
* [Convince]
    Player: I have a job to do. I know you took them, hand them over and I can go on my way. Mabye I can help you out later.
    Rabbit: And what could you help me with? Fine man, here.
    You receive the carrots. # give: carrots
    Player: I'll come back in a while, let me know if you think of anything.
    ~ NuetralTermsRabbit = true
    ~ Carrots = true
    -> DONE
* [Threaten]
    Player: Trust me man, if you don't give me the carrots, I will seriously mess up your day.
    Rabbit: Damn okay! Just stay away from me!
    You receive the carrots. # give: carrots
    ~ BadTermsRabbit = true
    ~ Carrots = true
    -> DONE

=== rabbit_after ===
// TODO: placeholder
{
    - GoodTermsRabbit :
        Rabbit: Talk to him and tell me what he says!
    - BadTermsRabbit:
        Rabbit: Get away from me dude. I don't want anything to do with you. 
    - else: 
        Rabbit: I don't have anything for you right now. 
}
->DONE

== rabbit_conclusion
{
    - GoodTermsRabbit :
        Rabbit: Have you talked to him?
        Player: Yeah, he said he only promised to give you carrot seeds. 
        Rabbit: Augh thats trash man! Hey, thanks for sticking up for me. 
        Player: Anytime. 
        ~ rabbit_1_done = true
    - BadTermsRabbit:
        Rabbit: Don't talk to me bro. 
        ~ rabbit_1_done = true
    - else: 
        Rabbit: Hey, I don't have anything for you right now. Talk later. 
        ~ rabbit_1_done = true
}

-> DONE


// ============================================================
// QUEST BOARD
// ============================================================
// Design notes (kept as a comment so they don't show up in dialogue):
// Random quests, a few at a time, regenerating when only 2 remain, possibly
// time-limited. Mostly financial incentive. Needs an in-game clock. Quests TBD.
=== quest_board ===
*{!fish_done}Collect Fish for the Otter
    Well, I might as well make some money
    ~fish_accepted = true
*{!crops_done}Harvest the Fetterman's field
    I can help these people out
    ~harvest_accepted = true
*{!aa_done}Attend a club meeting
    Huh, this looks interesting
    ~aa_accepted = true
-
-> DONE
== collect_crops
Fish {crops}/5 collected

// interact with the crops
{ crops == 1:
    This gotta be worth the money
}
{ crops == 3:
    How many more do I have to get? 
}
{ crops == 5:
    Okay, this is the last one
    Return the crops to Kyle
}

->DONE
== collect_fish
Fish {fish}/3 collected

// interact with the fish basket in the water
{ fish == 1:
    This doesn't seem too hard
}
{ fish == 2:
    Damn, these are a lot of fish!
}
{ fish == 3:
    This is getting heavy!
    Return the fish to the Otter
}

->DONE
== fish_merchant
{ 
    
    - fish < 3 && fish_accepted:
    Otter: You accepted my job? How's it coming along?
    *It's going alright
    Otter: Good to hear. 
    ->DONE
    *I'm making good time
    Otter: Nice, be done soon please. 
    ->DONE
    *Is there a point to all of this? 
    Otter: As long as you refuse to face the truth! 
    What?
    ->DONE
    - fish_accepted && fish == 3:
    Otter: Hell yeah! Thanks for your help. 
        ~fish = 0
        ~fish_done = true
    ->DONE
    - fish_accepted == false:
    *Hi there.
    Otter: Hows it goin.
    ->DONE
    - fish_done:
    Otter: Thanks again, I appreciate it. 
}

->DONE
== harvest_field
{ 
    
    - crops < 5 && harvest_accepted:
    Kyle: Since I broke my leg it's never been the same. Thanks for helping me out. 
    *Yeah, no problem
    ->DONE
    *How'd you break it? 
    Kyle: It's kinda embarrassing, but I went cliff diving and my leg hit a rock under the water. Thought it was deeper. 
    That sucks. 
    ->DONE
    *Will she forgive me if I keep helping you people? 
    Kyle: I have no idea what you're talking about bro. 
    ->DONE
    - harvest_accepted && crops == 5:
    Kyle: Niceee, it couldn't have been done without you. 
        ~crops = 0
        ~crops_done = true
    ->DONE
    - harvest_accepted == false:
    *Hey, what's up?
    Kyle: Just enjoying my day. 
    ->DONE
    - crops_done:
    Kyle: I can never repay you. 
}
->DONE
== Macy
{   aa_accepted: 
    Macy: Hey there Frog! Ready to get started? 
    *[Yeah, sure]
    Macy: Awesome!
    ->attend_aa_meeting
    *[No thank you]
    Macy: See you soon!
    ->DONE

}
// default
-(First)
{   aa_accepted == false && aa_done == false:
    
    {First == 1: Macy: Hi there Frog! How are you liking this place so far? }
    {First >= 1: Macy: Hi again! You starting to like this place? }
    *[How do you know who I am?]
        Macy: Well you are a frog afterall! Haha!
        **[That's not what I meant]
        Macy: Then what did you mean? 
        Nevermind. 
        ->DONE
        

    *[It's fine]
        Macy: Thats wonderfull. Stop and smell the roses, you know what I mean? 
        **[Yeah, I get you]
        Macy: Of course you do!
        ->DONE
        
    *[I don't like it]
        Macy: Oh no! I'm sorry to hear that, is there anything I can do? 
        **[Tell me how to get her back]
            Macy: We aren't there yet Frog, just hang tight!
    ->DONE
}

{   aa_done == true: 
    Macy: Reflect and let's pick this up next week. 

}

->DONE

== attend_aa_meeting

Macy: Okay guys! Theres a new face here, care to introduce yourself? 
*Uh, I saw the poster? 
Macy: Ahh yup! We put up an advertisement! Thanks for pointing that one out! Let's get started shall we? 
Player: Alrighty. 
*Hey everybody!
Everyone: Hello Frog. 
Player: Heh that was lowkey creepy how you all-
Everyone: No it's not, we are just like this. 
Player: Cool...
*I think I'm gonna go actually. 
Macy: Oh no! That's a shame, you can't put this off forever!
->DONE
-
Macy: Okay, to start, let's share how we all got here. Care to go first Frog? 
*[Not really]
Macy: Oh okay. What about you, Penguin? 
*[I woke up here]
Macy: Silly Frog, we already knew that! How did you GET here. We'll circle back to you. Penguin? 
*[I don't know]
Macy: That's okay, we can come back. What about you Penguin?
-
Penguin: I stole a pickup truck while blacked out. 
Macy: Ahh yes, that's terrible. What about you Hippo? 
Hippo: I robbed a gas station while six shots of Jäger
Macy: It's a tragedy! You see Frog? We are all here for a reason, so what's yours? 

*[This is definitely not what the poster made me believe this club meeting was gonna be about]
Macy: Oh Frog, it said it right on the front!
*[Can someone explain to me what is happening here?]
Macy: Are you drinking again?
*[I really don't know]
Macy: This is getting annoying Frog. Stop wasting everybody's time with this nonsense. 
-
Macy: Everyone, it seems our new friend is having a bit of an episode. We'll pick this up next Thursday yeah? 
Everybody: Yes. 
Macy: Good 
*[So that's it?]
Macy: Get your head on straight, man! We can't have you dragging everything down! Figure it out and come back next week. 
~aa_done = true

->DONE
