// SPDX-License-Identifier: Unlicense

pragma solidity ^0.8.0;
    // 15/12 changed all the projectAddress from projectOwner originally, maybe broke something
    // creating contract instances for each new project created
contract SpecificProjectContract {
    string public projectTitle;
    string public projectDescription;
    address payable public projectAddress;

    receive() external payable {}

    constructor(string memory _projectTitle, string memory _projectDescription, address payable _projectAddress) public {
        projectTitle = _projectTitle;
        projectDescription = _projectDescription;
        projectAddress = _projectAddress;
    }
}


contract Crowdfunding{
    uint256 projectCount;

    constructor() public { 
        projectCount = 0;
    }

    struct SpecificProjectInformation {
        uint256 projectID;
        string projectTitle;
        string projectDescription;
        address projectOwner; 
        address payable projectAddress; // used to store the contract address of each project
        uint256 projectParticipationAmount;
        uint256 projectTotalFundingAmount;
        address[] participants;
    }

    mapping(uint256 => SpecificProjectInformation) internal ProjectMapping; // map the unique struct SpecificProjectInformation with the key type being the ID number. Mapping is called ProjectMapping

        /* project owner should not have to put in their own address, this should be autoset in the struct with something like msg.sender */
    // setter function allowing project owners to list a project for crowdfunding, using the struct SpecificProjectInformation
    function createProject(string memory _projectTitle, string memory _projectDescription) public {
        projectCount++; // increase the project counter by 1 to assign a unique ID to each new project, by default is 0, so first project has ID of 1
        uint256 projectID = projectCount; // assign the project counter to the project ID, each new project struct will have a unique ID key
        SpecificProjectInformation memory newProject = SpecificProjectInformation(projectID, _projectTitle, _projectDescription, msg.sender, payable(address(0)), 0, 0, new address[](0));
        // create a new contract instance for each new project and store the project's address in the projectAddress field of the struct
        SpecificProjectContract contractInstance = new SpecificProjectContract(_projectTitle, _projectDescription, payable(msg.sender));
        newProject.projectAddress = payable(address(contractInstance));
        // create a new SpecificProjectInformation struct and assign it to the mapping, with key value = unique project ID
        ProjectMapping[projectID] = newProject; 
    }

    /* need to distinguish somehow between the project owner address and the project address */
    // getter function to be used to get the full details of a crowdfunding project by specifying its projectID
    function searchForProject(uint256 _projectID) public view returns (string memory, string memory, address, address, uint256, uint256) {
        //logic to ensure the project exists: check inequality, as you could put 0 or negative numbers
        require(_projectID <= projectCount, "This project does not exist"); 
        require(_projectID != 0, "This project does not exist");
        SpecificProjectInformation memory retrieveProject = ProjectMapping[_projectID];
        return(retrieveProject.projectTitle, retrieveProject.projectDescription, retrieveProject.projectOwner, retrieveProject.projectAddress, retrieveProject.projectParticipationAmount, retrieveProject.projectTotalFundingAmount);
    }

    // setter payable function allowing users to fund a certain project. The contributor's address, projectID, and projectParticipationAmount must be recorded
    function participateToProject(uint256 _projectID) public payable {
        // check if the project actually exists
        require(_projectID <= projectCount, "This project does not exist");
        require(_projectID != 0, "This project does not exist");
        SpecificProjectInformation memory retrieveProject = ProjectMapping[_projectID];
        // retrieve the contract instance of the project
        SpecificProjectContract contractInstance = SpecificProjectContract(retrieveProject.projectAddress);
        // call the transfer function on the contract instance
        retrieveProject.projectAddress.transfer(msg.value);

        // add the projectParticipationAmount with the amount contributed
        retrieveProject.projectParticipationAmount += msg.value;
        // update the projectTotalFundingAmount
        retrieveProject.projectTotalFundingAmount += msg.value;
        // store the contributor's address in an array to track all participants to a project
        uint256 index = retrieveProject.participants.length;
        address[] memory participants = new address[](index + 1);
        for (uint256 i = 0; i < index; i++) {
            participants[i] = retrieveProject.participants[i];
        }
        participants[index] = msg.sender;
        retrieveProject.participants = participants;
        // update the mapping
        ProjectMapping[_projectID] = retrieveProject;
    }

}
