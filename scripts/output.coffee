
flashcardsDiv     = document.getElementById 'flashcards'
flipFlashcard     = document.getElementById 'flip-flashcard'
nextFlashcard     = document.getElementById 'next-flashcard'
previousFlashcard = document.getElementById 'previous-flashcard'
flashcardNumber   = document.getElementById 'flashcard-number'
saveFlashcard     = document.getElementById 'save-to-your-flashcards'

saveFlashcardInterface = document.getElementById "save-flashcard-interface"
submitNewDeckButton    = document.getElementById 'save-deck'

printedMessage = no

printMessage = (message) ->
  if printedMessage then return # don't stack messages on top of each other

  h3 = document.createElement 'h3'
  h3.textContent = message
  h3.style = "display: flex; flex-direction: column; align-items: center"

  document.body.appendChild h3

  printedMessage = yes

  setTimeout (->
    document.body.removeChild h3
    printedMessage = no
  ), 1500

makeFlashcards = (input, findTarget) ->
  flashcards = []

  for line in input.split /\r?\n/
    found = findTarget line
    continue unless found

    [target, answer] = found

    flashcards.push
      question: line.replace target, answer.replace /\S/g, '_'
      answer: answer

  flashcards

# builds a finder from a regex with one capture group
matching = (regex) -> (line) ->
  match = line.match regex
  [regex, match[1]] if match

randomWord = (line) ->
  words = line.split(' ').filter (word) -> word.length > 3
  return unless words.length

  word = words[Math.floor(Math.random() * words.length)]
  [word, word]

parseInput                   = (input) -> makeFlashcards input, matching /_([^_]+)_/
parseInputWithMarkdown       = (input) -> makeFlashcards input, matching /\*\*([^*]+)\*\*/
parseInputWithCapitalization = (input) -> makeFlashcards input, matching /\b([A-Z]{2,})\b/
generateFlashcards           = (input) -> makeFlashcards input, randomWord

input = sessionStorage.getItem 'input'

if input is null
  printMessage 'No input found'
  return

shouldGenerateFlashcards = sessionStorage.getItem "generate-flashcards"
useCapitalization        = sessionStorage.getItem "use-capitalization-for-answers"
fileIsMarkdown           = sessionStorage.getItem "input-is-markdown"
useMarkdown              = sessionStorage.getItem "use-markdown"

if shouldGenerateFlashcards is "true" and useCapitalization is "true"
  alert "something went wrong"
  window.location.href = 'index.html'

# TODO: shouldn't this use .checked instead of checking the value manually?
# TODO: refactor this — assign flashcards to the conditional
flashcards = if shouldGenerateFlashcards is "true"
              generateFlashcards input
            else if fileIsMarkdown is "true"
              generateFlashcardsFromMarkdown input
            else if useMarkdown is "true"
              parseInputWithMarkdown input
            else
              parseInput input

if useCapitalization is "true"
  flashcards = parseInputWithCapitalization input

printMessage 'No flashcards found' if flashcards.length is 0

iterator = 0

showQuestion = (flashcard) ->
  question = document.getElementById 'flashcard-question'
  answer   = document.getElementById 'flashcard-answer'

  h3 = document.createElement 'h3'
  h3.id = 'flashcard-question'
  h3.textContent = flashcard.question

  if question then flashcardsDiv.replaceChild h3, question
  else flashcardsDiv.appendChild h3
  answer?.remove()

handleNextFlashcard = ->
  if iterator >= flashcards.length
    printMessage "That was your final flashcard."
    return

  showQuestion flashcards[iterator]
  iterator += 1
  flashcardNumber.textContent = iterator

handleFlippingFlashcard = ->

  flashcardAnswer = document.getElementById 'flashcard-answer'
  flashcard = flashcards[iterator - 1]

  h3 = document.createElement 'h3'
  h3.textContent = flashcard.answer
  h3.id = 'flashcard-answer'

  if flashcardAnswer is null
    flashcardsDiv.appendChild h3
    return

  flashcardsDiv.replaceChild h3, flashcardAnswer

handlePreviousFlashcard = ->
  if iterator <= 1
    printMessage "You are on the first card of the deck."
    return

  iterator -= 1
  showQuestion flashcards[iterator - 1]
  flashcardNumber.textContent = iterator

handleSubmittingNewDeck = ->
  deckName = document.getElementById('deck-name').value

  if deckName is ''
    printMessage 'The deck name field is empty. Please fill it out.'
    return

  saveFlashcards deckName, flashcards
  printMessage "Deck saved as #{ deckName }"

saveFlashcards = (deckName, flashcards) ->
  decks = JSON.parse(localStorage.getItem("decks") or '{}') # get saved flashcards

  # if the deck already exists
  if decks[deckName]?
    printMessage "A deck with the name #{ deckName } already exists."
    if confirm "A deck with the name #{ deckName } already exists.\nDo you want to overwrite this deck?"
      decks[deckName] = flashcards
      localStorage.setItem "decks", JSON.stringify decks
    else
      return

  decks[deckName] = flashcards
  localStorage.setItem "decks", JSON.stringify decks

  # hide the form
  saveFlashcardInterface.style.display = "none"
  # clear the input field
  document.getElementById('deck-name').value = ''

nextFlashcard.addEventListener       'click', handleNextFlashcard
flipFlashcard.addEventListener       'click', handleFlippingFlashcard
previousFlashcard.addEventListener   'click', handlePreviousFlashcard
submitNewDeckButton.addEventListener 'click', handleSubmittingNewDeck
saveFlashcard.addEventListener       'click', ->
  saveFlashcardInterface.style.display =
    if saveFlashcardInterface.style.display is "none" then "block" else "none"

# load the first flashcard automatically
nextFlashcard.click()

