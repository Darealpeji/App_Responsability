export type WorldArtKind = 'prairie' | 'canyon' | 'lagon';

export interface DemoLevel {
  id: string;
  number: number;
  label: string;
}

export interface DemoWorld {
  id: string;
  name: string;
  tagline: string;
  art: WorldArtKind;
  levels: DemoLevel[];
}

export interface DemoReward {
  id: string;
  kind: 'trophy' | 'badge' | 'object';
  name: string;
  description: string;
  condition: string;
  icon: 'trophy' | 'star' | 'gem' | 'crown' | 'chest' | 'bolt' | 'heart' | 'medal';
}

export const WORLDS: DemoWorld[] = [
  {
    id: 'prairie-des-nuages',
    name: 'Prairie des nuages',
    tagline: 'Des collines douces et un château perché dans le ciel.',
    art: 'prairie',
    levels: [
      { id: 'p1', number: 1, label: 'Le chemin de départ' },
      { id: 'p2', number: 2, label: 'Les fleurs sauvages' },
      { id: 'p3', number: 3, label: 'La colline aux moulins' },
      { id: 'p4', number: 4, label: 'Le pont de bois' },
      { id: 'p5', number: 5, label: 'Le château des nuages' },
    ],
  },
  {
    id: 'canyon-dore',
    name: 'Canyon doré',
    tagline: 'Un canyon baigné de soleil où dorment des trésors anciens.',
    art: 'canyon',
    levels: [
      { id: 'c1', number: 1, label: 'L entrée du canyon' },
      { id: 'c2', number: 2, label: 'Les rochers rouges' },
      { id: 'c3', number: 3, label: 'La grotte secrète' },
      { id: 'c4', number: 4, label: 'Le pont de corde' },
      { id: 'c5', number: 5, label: 'Le sommet doré' },
    ],
  },
  {
    id: 'lagon-magique',
    name: 'Lagon magique',
    tagline: 'Une île turquoise entourée d une eau pleine de magie.',
    art: 'lagon',
    levels: [
      { id: 'l1', number: 1, label: 'La plage de sable fin' },
      { id: 'l2', number: 2, label: 'Les palmiers penchés' },
      { id: 'l3', number: 3, label: 'La cascade secrète' },
      { id: 'l4', number: 4, label: 'Le récif aux poissons' },
      { id: 'l5', number: 5, label: 'Le phare de l île' },
    ],
  },
];

export const REWARDS: DemoReward[] = [
  {
    id: 'premier-pas',
    kind: 'badge',
    name: 'Premier pas',
    description: 'Termine ton tout premier niveau.',
    condition: '1 niveau terminé',
    icon: 'medal',
  },
  {
    id: 'explorateur',
    kind: 'badge',
    name: 'Explorateur',
    description: 'Termine 3 niveaux dans le monde de ton choix.',
    condition: '3 niveaux terminés',
    icon: 'star',
  },
  {
    id: 'ami-des-etoiles',
    kind: 'trophy',
    name: 'Ami des étoiles',
    description: 'Récolte 10 étoiles au total.',
    condition: '10 étoiles au total',
    icon: 'trophy',
  },
  {
    id: 'champion-prairie',
    kind: 'trophy',
    name: 'Champion de la prairie',
    description: 'Termine les 5 niveaux de la Prairie des nuages.',
    condition: 'Prairie des nuages terminée',
    icon: 'crown',
  },
  {
    id: 'chercheur-de-tresor',
    kind: 'object',
    name: 'Coffre au trésor',
    description: 'Ouvre le coffre en terminant 8 niveaux.',
    condition: '8 niveaux terminés',
    icon: 'chest',
  },
  {
    id: 'eclair-de-genie',
    kind: 'object',
    name: 'Éclair de génie',
    description: 'Gagne 20 étoiles au total.',
    condition: '20 étoiles au total',
    icon: 'bolt',
  },
  {
    id: 'coeur-vaillant',
    kind: 'badge',
    name: 'Cœur vaillant',
    description: 'Termine un niveau dans chaque monde.',
    condition: '1 niveau dans chaque monde',
    icon: 'heart',
  },
  {
    id: 'roi-de-l-aventure',
    kind: 'trophy',
    name: 'Roi de l aventure',
    description: 'Termine tous les niveaux de tous les mondes.',
    condition: 'Tous les niveaux terminés',
    icon: 'gem',
  },
];

export const AVATARS = [
  { id: 'nova', label: 'Nova' },
  { id: 'pimo', label: 'Pimo' },
  { id: 'lila', label: 'Lila' },
  { id: 'rouki', label: 'Rouki' },
] as const;

export const DEFAULT_PROFILE = {
  name: 'Aventurier',
  avatarId: 'nova',
};

export const levelKey = (worldId: string, levelId: string) => `${worldId}/${levelId}`;
