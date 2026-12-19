# Layering

## Self Layers

* Layer 1: Player
* Layer 2: Walls
* Layer 3: Thruster
* Layer 4: Checkpoints
* Layer 5: EffectBlocks

## Collisions With

* Player: Self(1) & walls(2) & checkpoints(4) & effectblocks(5)
* Walls: Self(2) & player(1)
* Thruster: Walls(2)
* Checkpoints: Self(4) & player(1)
* EffectBlocks: Self(5) & player(1)