export const GuardianState = Object.freeze({ IDLE:"IDLE", ATTACK:"ATTACK", COOLDOWN:"COOLDOWN", DEFEATED:"DEFEATED" });

export const GUARDIANS = Object.freeze({
  5: { name:"VEX-01", title:"THE GATEKEEPER", hp:220, pattern:"volley", line:"आगे का रास्ता बंद है। वापस लौट जाओ!" },
  10:{ name:"SOLARIS WARDEN", title:"THE SUN KEEPER", hp:280, pattern:"ring", line:"इन खनिजों पर मेरा अधिकार है!" },
  15:{ name:"ASTRAL SENTINEL", title:"THE HUNTER", hp:340, pattern:"target", line:"तुम्हारी हर चाल मैंने पहले ही पढ़ ली है।" },
  20:{ name:"THE ECLIPSE PRIME", title:"THE FINAL ECLIPSE", hp:440, pattern:"prime", line:"Eclipse के अंधेरे में तुम्हारा सफ़र यहीं खत्म होता है!" }
});

export class Guardian {
  constructor(config, hooks={}) {
    this.config=config; this.hooks=hooks; this.maxHp=config.hp; this.hp=config.hp;
    this.state=GuardianState.IDLE; this.stateTimer=0; this.attackTimer=0;
    this.telegraph=.75; this.attackDuration=1.8; this.cooldownDuration=2;
    this.weaknessMultiplier=1.5; this.isWeaknessExposed=false; this.attackFired=false;
  }
  changeState(next) {
    if(this.state===GuardianState.DEFEATED) return;
    this.state=next; this.stateTimer=0; this.isWeaknessExposed=next===GuardianState.COOLDOWN;
    if(next===GuardianState.ATTACK){this.attackTimer=0;this.attackFired=false;}
    this.hooks.onState?.(next,this);
  }
  update(dt, inRange=true) {
    if(this.state===GuardianState.DEFEATED) return;
    this.stateTimer+=dt;
    if(this.state===GuardianState.IDLE){if(inRange)this.changeState(GuardianState.ATTACK);return;}
    if(this.state===GuardianState.ATTACK){
      this.attackTimer+=dt;
      if(this.attackTimer>=this.telegraph && !this.attackFired){
        this.attackFired=true; this.hooks.onAttack?.(this.config.pattern,this);
      }
      if(this.attackTimer>=this.attackDuration)this.changeState(GuardianState.COOLDOWN);
      return;
    }
    if(this.state===GuardianState.COOLDOWN && this.stateTimer>=this.cooldownDuration)
      this.changeState(inRange?GuardianState.ATTACK:GuardianState.IDLE);
  }
  takeDamage(amount) {
    if(this.state===GuardianState.DEFEATED || !Number.isFinite(amount) || amount<=0) return 0;
    const dealt=amount*(this.isWeaknessExposed?this.weaknessMultiplier:1);
    this.hp=Math.max(0,this.hp-dealt);
    if(this.hp===0)this.changeState(GuardianState.DEFEATED);
    return dealt;
  }
}
