import 'pack.dart';

const List<Pack> packs = [everydayPack, naturePack, indoorsPack];

const everydayPack = Pack(
  id: 'everyday',
  name: 'Everyday Prompts',
  description: 'Gentle prompts for noticing good things nearby.',
  prompts: [
    Prompt(
      id: 'everyday_001',
      text: 'Something small that made your day better.',
      category: 'joy',
    ),
    Prompt(
      id: 'everyday_002',
      text: 'A quiet moment worth remembering.',
      category: 'calm',
    ),
    Prompt(
      id: 'everyday_003',
      text: 'A little bit of light.',
      category: 'light',
    ),
  ],
);

const naturePack = Pack(
  id: 'nature',
  name: 'Nature Prompts',
  description: 'Small details from the world outside.',
  prompts: [
    Prompt(id: 'nature_001', text: 'Something growing.', category: 'nature'),
    Prompt(
      id: 'nature_002',
      text: 'A texture from nature.',
      category: 'nature',
    ),
  ],
);

const indoorsPack = Pack(
  id: 'indoors',
  name: 'Indoor Prompts',
  description: 'Small details from the world inside.',
  prompts: [
    Prompt(
      id: 'indoors_001',
      text: 'Something inside that should be outside.',
      category: 'indoors',
    ),
    Prompt(
      id: 'indoors_002',
      text: 'A texture from indoors.',
      category: 'indoors',
    ),
  ],
);
