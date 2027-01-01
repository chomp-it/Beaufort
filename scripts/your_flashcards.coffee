
$ = (id) -> document.getElementById id
getDecks = -> JSON.parse localStorage.getItem "decks"

flashcardsContainer = $ "your-flashcards-container"
addNewDeckButton    = $ "add-deck"
addNewDeckInterface = $ "add-deck-interface"
saveDeckButton      = $ "save-deck"


foundFlashcards = getDecks()

printMessage = (message) ->
  h3                 = document.createElement "h3"
  h3.className       = "psuedoparagraph"
  h3.innerHTML       = message
  h3.style.textAlign = "center"
  document.body.appendChild h3

  setTimeout ->
    document.body.removeChild h3
  , 2000

if foundFlashcards is null
  h3 = document.createElement "h3"
  h3.className = "psuedoparagraph"
  h3.innerHTML = "You don't have any saved flashcards yet. But you can add some!"
  flashcardsContainer.appendChild h3
else
  for deckName, cards of foundFlashcards
    do (deckName, cards) ->
      h2 = document.createElement "h2"
      h2.innerHTML = deckName
      flashcardsContainer.appendChild h2

      button = document.createElement "button"
      button.innerHTML = "Delete this deck"
      # delete deck when clicked
      button.addEventListener "click", ->
        decks = getDecks()
        delete decks[deckName]
        localStorage.setItem "decks", JSON.stringify decks
        window.location.reload()
      flashcardsContainer.appendChild button

      for card in cards
        question = document.createElement "p"
        question.innerHTML = card.question
        flashcardsContainer.appendChild question

        answer = document.createElement "p"
        answer.innerHTML = card.answer
        flashcardsContainer.appendChild answer

handleAddingNewDeck = ->
  addNewDeckInterface.style.display = if addNewDeckInterface.style.display is "block"
                                        "none"
                                      else
                                        "block"

saveDeck = ->
  rawInput          = $("input").value
  useCapitalization = $ "use-capitalization-for-answers"
  useMarkdown       = $ "use-markdown-for-answers"
  newDeckName       = $("deck-name").value

  return if rawInput.length is 0

  if useCapitalization.checked and useMarkdown.checked
    printMessage "You can't use both capitalization and markdown for answers — please pick only one."
    return

  parsedInput = if useCapitalization.checked
                  parseInputWithCapitalization()
                else if  useMarkdown.checked
                  parseInputWithMarkdown()
                else
                  parseInput()

  # now save the deck with the generated flashcards
  decks = getDecks()

  unless decks[newDeckName]?
    return unless confirm("A deck with the name #{ newDeckName } already exists. Do you want to overwrite it?")

  decks[newDeckName] = parsedInput
  localStorage.setItem "decks", JSON.stringify decks

  parsedInput

addNewDeckButton.addEventListener "click", ->
  handleAddingNewDeck()

saveDeckButton.addEventListener "click", ->
  saveDeck()
